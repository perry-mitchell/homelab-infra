# model.delivery registry - a self-hosted Hugging Face model registry.
#
# Models are mirrored from huggingface.co into an on-disk store and served
# from there, so clients keep working with no route to Hugging Face:
#
#   export HF_ENDPOINT=https://models.atlas-dragon.ts.net
#   export HF_TOKEN=<registry token, not the HF one>
#
# Data layout is fixed by the app: REGISTRY_DATA holds registry.db (SQLite,
# WAL), blobs/, backups/ and tmp/. Staged files are promoted tmp/ -> blobs/
# with os.Rename, so all four must live on ONE filesystem - one NFS volume
# here, not a split of SQLite on Longhorn and blobs on NFS (EXDEV).
#
# The container is distroless (no shell), so no exec liveness probe is
# possible; /healthz is available for external checks.
module "app_model_registry" {
  source = "../../modules-harvester/service"

  cluster_name = var.cluster_name
  containers = {
    registry = {
      environment = {
        # Mirrored content only: clients can never make the registry fetch
        # from Hugging Face. Add models with `modelctl mirror`.
        REGISTRY_PULL_THROUGH = "false"

        # Tailscale-only exposure, so reads stay open (a home network) and
        # only writes and mirroring need a token.
        REGISTRY_REQUIRE_AUTH = "false"

        # Never let the server print an admin token into the pod log.
        REGISTRY_REQUIRE_ADMIN_TOKEN = "true"
        REGISTRY_ADMIN_TOKEN         = var.model_registry.admin_token

        # Server-side token for huggingface.co, used by every mirror, so
        # private and gated repositories work. Empty = public repositories
        # only.
        REGISTRY_UPSTREAM       = "https://huggingface.co"
        REGISTRY_UPSTREAM_TOKEN = var.model_registry.hf_token

        REGISTRY_DATA    = "/data"
        REGISTRY_STORAGE = "filesystem"

        # Metadata snapshots beside the blobs, so a lost registry.db is
        # recoverable with `modelctl restore`.
        REGISTRY_BACKUP_INTERVAL = "24h"
        REGISTRY_BACKUP_KEEP     = "14"

        # Repositories mirrored with `modelctl mirror --follow` are checked
        # against Hugging Face once a day. Force a check with `modelctl sync`.
        REGISTRY_SYNC_INTERVAL = "24h"

        # The image is distroless: no shell and no /usr/bin/env, so
        # `kubectl exec ... -- /modelctl ...` sees only the variables the
        # container already has. Baking the client endpoint and admin token
        # in makes mirroring one command:
        #   kubectl -n agents exec deploy/models -- /modelctl mirror <org>/<model>
        MODELCTL_ENDPOINT = "http://127.0.0.1:8080"
        MODELCTL_TOKEN    = var.model_registry.admin_token

        TZ = "Europe/Helsinki"
      }
      # The image runs as nonroot (65532); the CSI driver creates the NFS
      # subdirectory root-owned, so both settings are needed or the store is
      # unwritable (verified against the cluster).
      fs_group = 65532
      run_as = {
        group = 65532
        user  = 65532
      }
      image = local.images.model_registry
      nfs_mounts = {
        data = {
          create_subdir   = true
          container_path  = "/data"
          nfs_export      = var.nfs_storage.models.export
          nfs_server      = var.nfs_storage.models.host
          storage_request = "2000Gi"
        }
      }
      ports = [
        {
          container          = 8080
          service            = 80
          tailscale_hostname = "models"
        },
        {
          # In-cluster clients: HF_ENDPOINT=http://models.agents.svc.cluster.local
          container         = 8080
          internal_hostname = "models"
          service           = 80
        }
      ]
      resources = {
        cpu_limit      = "2000m"
        cpu_request    = "250m"
        memory_limit   = "2Gi"
        memory_request = "512Mi"
      }
    }
  }
  # registry.db is SQLite in WAL mode: a soft mount turns a transient server
  # stall into EIO and can corrupt the only record of which blobs make up
  # which revision.
  nfs_mount_options = ["hard", "proto=tcp", "nconnect=4", "noatime"]

  longhorn_storage_class = var.longhorn_storage_class
  name                   = "models"
  namespace              = kubernetes_namespace.agents.metadata.0.name
  replicas               = local.deployments_enabled.service ? 1 : 0
}
