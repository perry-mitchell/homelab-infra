# Model registry — offline copies of Hugging Face models

Self-hosted [model.delivery registry](https://github.com/model-delivery/registry)
(`ghcr.io/model-delivery/registry`, pinned in `init_versions.tf`). Holds full
offline copies of Hugging Face models and datasets, served over the
Hugging Face-compatible API.

Config: `applications/harvester/app_model_registry.tf` — namespace `agents`,
app name `models`.

## Endpoints

| | |
|---|---|
| Web UI / API | `https://models.atlas-dragon.ts.net` (Tailscale ingress) |
| In-cluster | `http://models.agents.svc.cluster.local` |
| Health | `GET /healthz` |
| Prometheus | `GET /metrics` — metric prefix `modelregistry_` |

Any `huggingface_hub`-based client (transformers, diffusers, `hf` CLI) works by
changing one variable — the token is a **registry** token, never the HF one:

```bash
export HF_ENDPOINT=https://models.atlas-dragon.ts.net
export HF_TOKEN=<md_... registry token>
python -c "from huggingface_hub import snapshot_download; snapshot_download('meta-llama/Llama-3.2-1B')"
```

Downloads are open inside the tailnet (`REGISTRY_REQUIRE_AUTH=false`); writes
and mirroring need a token. The web UI signs in with the same token.

## Storage

One NFS volume from unraid (`/mnt/user/models`, `nfs_storage.models`), mounted
at `/data`. It holds everything the registry owns:

```
/data/registry.db   SQLite metadata (WAL) - the only record of which blobs make up which revision
/data/blobs/        content-addressed model files, sha256, deduplicated
/data/backups/      metadata snapshots every 24h (14 kept)
/data/tmp/          staging; files are promoted to blobs/ with os.Rename
```

The rename in the last line is why `registry.db`, `tmp/` and `blobs/` must be on
**one** filesystem — do not split them across Longhorn and NFS (`EXDEV`).

The volume is `Retain`, so deleting the app or the PVC does not delete the
models on unraid. It is provisioned at 2 TiB (`storage_request` in
`app_model_registry.tf`); unraid reports ~147 TiB free, so raising that number
is cheap and the CSI class allows expansion.

The container runs as uid/gid 65532 with `fs_group = 65532`. Both are required:
the NFS CSI driver creates the subdirectory root-owned, and 65532 cannot write
to it without the fsGroup chown.

`nfs_mount_options` overrides the module's default soft mount with a hard mount
(`hard`, `proto=tcp`, `nconnect=4`, `noatime`). A soft mount turns a transient
unraid stall into `EIO`, which can corrupt `registry.db`.

## Adding models

The image is distroless (no shell, no `env`), so `MODELCTL_ENDPOINT` and
`MODELCTL_TOKEN` are baked into the container environment — `kubectl exec` into
the pod and `modelctl` just works:

```bash
export KUBECONFIG=applications/harvester/kube.config

# one model, whole default branch, verified against upstream digests
kubectl -n agents exec deploy/models -- /modelctl mirror meta-llama/Llama-3.2-1B

# a specific revision, or every branch and tag
kubectl -n agents exec deploy/models -- /modelctl mirror org/model --revision v1.2.0
kubectl -n agents exec deploy/models -- /modelctl mirror org/model --all-refs

# keep it in sync with upstream from now on (checked once a day)
kubectl -n agents exec deploy/models -- /modelctl mirror org/model --follow

# datasets
kubectl -n agents exec deploy/models -- /modelctl mirror --repo-type dataset org/data

# what is here, and is it healthy
kubectl -n agents exec deploy/models -- /modelctl list
kubectl -n agents exec deploy/models -- /modelctl inspect org/model
kubectl -n agents exec deploy/models -- /modelctl follow list
kubectl -n agents exec deploy/models -- /modelctl verify     # re-check every stored file
```

Pull-through caching is **off** (`REGISTRY_PULL_THROUGH=false`): a model the
registry does not hold answers `404` rather than silently starting a
multi-gigabyte download from Hugging Face. Everything served was explicitly
mirrored. Turn it on only with `REGISTRY_PULL_THROUGH_ALLOW` and
`REGISTRY_PULL_THROUGH_MAX_FILE_BYTES` set.

Check a dataset's size upstream before mirroring: dataset repositories can be
terabytes, and `mirror --repo-type dataset` copies a whole revision.

## Credentials

In `terraform.tfvars` (gitignored), variable `model_registry`:

| Key | Purpose |
|---|---|
| `admin_token` | Registry admin token — `MODELCTL_TOKEN`, web UI sign-in |
| `hf_token` | Hugging Face token used **server-side** for every mirror; empty = public repos only |

Gated models (`meta-llama/*` and friends) need `hf_token` to be a HF token that
has been granted access to them; the registry sends it upstream on mirror, never
to clients.

For day-to-day use, mint narrower tokens instead of sharing the admin token:

```bash
kubectl -n agents exec deploy/models -- /modelctl token create laptop --role read
kubectl -n agents exec deploy/models -- /modelctl token create ci --role write
kubectl -n agents exec deploy/models -- /modelctl token list
kubectl -n agents exec deploy/models -- /modelctl token revoke laptop
```

Rotating `admin_token` and re-applying replaces it on the next start
(`REGISTRY_ADMIN_TOKEN` is applied at every start, and
`REGISTRY_REQUIRE_ADMIN_TOKEN=true` stops the server ever printing a generated
token into the pod log).

## Backup and restore

Metadata is snapshotted into `/data/backups` every 24h; the blobs themselves are
on unraid already. If `registry.db` is lost:

```bash
kubectl -n agents exec deploy/models -- /modelctl backup list
# registry stopped, then:
modelctl restore --latest        # against the same /data directory
```

## In case of failure

 * `kubectl -n agents logs deploy/models` — the registry logs to stderr, plain
   text. Look for `aborted a download` (upstream sent bytes that failed the
   digest check) and bucket/upstream errors.
 * Pod stuck in `CreateContainerConfigError` or `mkdir ...: Permission denied`
   in the log: `fs_group`/`run_as` drifted from 65532, or unraid's `models`
   share is exported read-only. Check `showmount -e 192.168.0.101` and, from a
   probe pod, that `mkdir` into the mount succeeds.
 * `Stale file handle`: unraid restarted or moved the export. Delete the pod to
   force a remount.
 * A mirror that died part-way leaves nothing half-imported; re-run
   `modelctl mirror` and it resumes from what is already stored.
 * `tofu destroy` of this module leaves `/mnt/user/models` populated (Retain).
   Clearing it on unraid is the only way to reclaim the space.
