locals {
  # In-cluster FQDN of the helm release service (the k3s-era nextcloud-local
  # service no longer exists in this stack)
  nextcloud_k8s_host = join(".", [
    "nextcloud",
    kubernetes_namespace.storage.metadata[0].name,
    "svc.cluster.local"
  ])
  nextcloud_host = "nextcloud.${var.tailscale_tailnet}"
  nextcloud_url = "https://${local.nextcloud_host}"
}

#region DB
module "db_nextcloud_mariadb" {
  source = "../../modules-harvester/service"

  cluster_name = var.cluster_name
  containers = {
    "nextcloud-mariadb" = {
      environment = {
        MARIADB_ROOT_PASSWORD = var.db_mariadb_root
        TZ                    = "Europe/Helsinki"
      }
      image = local.images.nextcloud_db
      longhorn_mounts = {
        mysql = {
          container_path  = "/var/lib/mysql"
          storage_request = "25Gi"
        }
      }
      ports = [
        {
          container         = 3306
          internal_hostname = "nextcloud-mariadb"
          service           = 3306
        }
      ]
    }
  }
  longhorn_storage_class = var.longhorn_storage_class
  name                   = "nextcloud-mariadb"
  namespace              = kubernetes_namespace.storage.metadata.0.name
  replicas = local.deployments_enabled.datasource ? 1 : 0
}

resource "random_password" "nextcloud_database_user" {
  length  = 32
  special = false
}

module "db_init_nextcloud" {
  source = "../../modules-harvester/mysql-init"

  depends_on = [module.db_nextcloud_mariadb]

  create_database = "nextcloud"
  create_user = {
    password = random_password.nextcloud_database_user.result
    username = "nextcloud"
  }
  db_host     = "nextcloud-mariadb"
  db_password = var.db_mariadb_root
  db_username = "root"
  grant_users = {
    "nextcloud" = "nextcloud"
  }
  name      = "nextcloud"
  namespace = kubernetes_namespace.storage.metadata.0.name
}
#endregion

#region Storage
resource "kubernetes_storage_class" "nextcloud_storage_nfs" {
  metadata {
    name = "nfs-nextcloud-appdata-data"
  }

  storage_provisioner    = "nfs.csi.k8s.io"
  reclaim_policy         = "Retain"
  volume_binding_mode    = "Immediate"
  allow_volume_expansion = true

  parameters = {
    server = var.nfs_storage.appdata.host
    share  = var.nfs_storage.appdata.export
    subDir = "nfsmanual-${kubernetes_namespace.storage.metadata[0].name}-nextcloud-data"
  }
}
#endregion

#region Helm
resource "helm_release" "nextcloud" {
  depends_on = [module.db_init_nextcloud]

  name      = "nextcloud"
  namespace = kubernetes_namespace.storage.metadata[0].name

  repository = "https://nextcloud.github.io/helm"
  chart      = "nextcloud"
  version    = "8.5.2"
  wait       = true

  set {
    name  = "nextcloud.host"
    value = local.nextcloud_host
  }

  # Pinned via image tag instead of the chart's appVersion (32.0.1). The chart
  # uses the tag verbatim, so the flavor suffix (-apache) is required. Nextcloud
  # upgrades must step one major at a time - 33 -> 34 -> 35 in later applies.
  set {
    name  = "image.tag"
    value = local.images.nextcloud.tag
  }

  set {
    name  = "nextcloud.username"
    value = var.nextcloud_auth.username
  }

  set {
    name  = "nextcloud.password"
    value = var.nextcloud_auth.password
  }

  set {
    name = "nextcloud.trustedDomains"
    value = join(" ", [
      "nextcloud",
      local.nextcloud_host,
      local.nextcloud_k8s_host
    ])
  }

  set {
    name  = "nextcloud.datadir"
    value = "/var/www/html/data"
  }

  set {
    name  = "ingress.enabled"
    value = "false"
  }

  # Database

  set {
    name  = "internalDatabase.enabled"
    value = "false"
  }

  set {
    name  = "externalDatabase.enabled"
    value = "true"
  }

  set {
    name  = "externalDatabase.type"
    value = "mysql"
  }

  set {
    name  = "externalDatabase.host"
    value = "nextcloud-mariadb:3306"
  }

  set {
    name  = "externalDatabase.database"
    value = "nextcloud"
  }

  set {
    name  = "externalDatabase.user"
    value = "nextcloud"
  }

  set {
    name  = "externalDatabase.password"
    value = random_password.nextcloud_database_user.result
  }

  set {
    name  = "redis.enabled"
    value = "true"
  }

  set {
    name  = "redis.auth.enabled"
    value = "false"
  }

  set {
    name  = "redis.global.storageClass"
    value = var.longhorn_storage_class
  }

  # Persistence

  set {
    name  = "persistence.enabled"
    value = "true"
  }

  set {
    name  = "persistence.storageClass"
    value = var.longhorn_storage_class
  }

  set {
    name  = "persistence.size"
    value = "30Gi"
  }

  set {
    name  = "persistence.nextcloudData.enabled"
    value = "true"
  }

  set {
    name  = "persistence.nextcloudData.storageClass"
    value = kubernetes_storage_class.nextcloud_storage_nfs.metadata.0.name
  }

  set {
    name  = "persistence.nextcloudData.size"
    value = "500Gi"
  }

  # Proxies

    set {
    name  = "nextcloud.extraEnv[0].name"
    value = "OVERWRITEPROTOCOL"
  }

  set {
    name  = "nextcloud.extraEnv[0].value"
    value = "https"
  }

  set {
    name  = "nextcloud.extraEnv[1].name"
    value = "OVERWRITECLIURL"
  }

  set {
    name  = "nextcloud.extraEnv[1].value"
    value = local.nextcloud_url
  }

  set {
    name  = "nextcloud.extraEnv[2].name"
    value = "TRUSTED_PROXIES"
  }

  set {
    name  = "nextcloud.extraEnv[2].value"
    value = "10.0.0.0/8 172.16.0.0/12 192.168.0.0/16"
  }

  # Shutdown

  set {
    name  = "replicaCount"
    value = local.deployments_enabled.service ? 1 : 0
  }

  set {
    name  = "cronjob.enabled"
    value = local.deployments_enabled.service
  }

  set {
    name  = "redis.master.count"
    value = local.deployments_enabled.datasource ? 1 : 0
  }

  set {
    name  = "redis.replica.replicaCount"
    value = local.deployments_enabled.datasource ? 3 : 0
  }

  # Declarative config.php overrides: Nextcloud loads config/*.config.php after
  # config.php, later files winning per key, so this converges trusted_domains
  # over whatever the installer or occ commands wrote before. The chart hashes
  # the configs into a pod annotation, so any change rolls the deployment on
  # the next apply - no manual occ needed.
  values = [
    yamlencode({
      nextcloud = {
        configs = {
          "harvester.config.php" = <<-EOT
            <?php
            $CONFIG = array (
              'trusted_domains' => array (
                0 => 'nextcloud',
                1 => '${local.nextcloud_host}',
                2 => '${local.nextcloud_k8s_host}',
              ),
            );
          EOT
        }
      }
    })
  ]
}
#endregion

#region App bootstrap
# One-shot Nextcloud occ job, mirroring the mysql-init pattern: sets the
# background jobs mode to system cron and installs apps from the app store.
# Idempotent - re-running re-enables existing apps and background:cron is a
# no-op once set. The kubernetes Job template is immutable, so after changing
# the app list below, re-run the job with:
#   tofu taint kubernetes_job.nextcloud_app_install
resource "kubernetes_job" "nextcloud_app_install" {
  depends_on = [helm_release.nextcloud]

  metadata {
    name      = "nextcloud-app-install"
    namespace = kubernetes_namespace.storage.metadata[0].name
  }

  spec {
    backoff_limit = 4

    template {
      metadata {
        name = "nextcloud-app-install"
      }

      spec {
        # Both nextcloud PVCs are RWO - this job must land on the same node
        # as the running nextcloud pod to attach them.
        affinity {
          pod_affinity {
            required_during_scheduling_ignored_during_execution {
              label_selector {
                match_labels = {
                  "app.kubernetes.io/component" = "app"
                  "app.kubernetes.io/instance"  = "nextcloud"
                  "app.kubernetes.io/name"      = "nextcloud"
                }
              }

              topology_key = "kubernetes.io/hostname"
            }
          }
        }

        container {
          name    = "nextcloud-app-install"
          image   = "${local.images.nextcloud.uri}:${local.images.nextcloud.tag}"
          command = ["/bin/sh", "-c"]

          args = [
            <<-EOT
              set -e
              cd /var/www/html
              php occ background:cron
              for app in paperless_sync; do
                if php occ app:list --output=json | grep -q "\"$app\""; then
                  php occ app:enable "$app" || true
                else
                  php occ app:install "$app"
                fi
              done
            EOT
          ]

          # occ refuses to run as anyone other than the owner of config.php
          security_context {
            run_as_group = 33
            run_as_user  = 33
          }

          volume_mount {
            mount_path = "/var/www/html"
            name       = "nextcloud-main"
            sub_path   = "html"
          }

          volume_mount {
            mount_path = "/var/www/html/config"
            name       = "nextcloud-main"
            sub_path   = "config"
          }

          volume_mount {
            mount_path = "/var/www/html/custom_apps"
            name       = "nextcloud-main"
            sub_path   = "custom_apps"
          }

          volume_mount {
            mount_path = "/var/www/tmp"
            name       = "nextcloud-main"
            sub_path   = "tmp"
          }

          volume_mount {
            mount_path = "/var/www/html/data"
            name       = "nextcloud-data"
            sub_path   = "data"
          }
        }

        volume {
          name = "nextcloud-main"

          persistent_volume_claim {
            claim_name = "nextcloud-nextcloud"
          }
        }

        volume {
          name = "nextcloud-data"

          persistent_volume_claim {
            claim_name = "nextcloud-nextcloud-data"
          }
        }

        restart_policy = "Never"
      }
    }
  }
}
#endregion

#region Ingress
resource "kubernetes_service" "nextcloud_tailscale" {
  metadata {
    name      = "nextcloud-tailscale"
    namespace = kubernetes_namespace.storage.metadata[0].name
  }

  spec {
    selector = {
      "app.kubernetes.io/component" = "app"
      "app.kubernetes.io/instance"  = "nextcloud"
      "app.kubernetes.io/name"      = "nextcloud"
    }

    port {
      name        = "http"
      port        = 80
      target_port = 80
    }
  }
}

resource "kubernetes_ingress_v1" "nextcloud_tailscale" {
  metadata {
    name        = "nextcloud-tailscale"
    namespace   = kubernetes_namespace.storage.metadata[0].name
    annotations = {}
  }

  spec {
    ingress_class_name = "tailscale"

    tls {
      hosts = [
        local.nextcloud_host
      ]
      secret_name = "nextcloud-tls"
    }

    dynamic "rule" {
      for_each = toset([
        local.nextcloud_host
      ])

      content {
        host = rule.value

        http {
          path {
            path      = "/"
            path_type = "Prefix"

            backend {
              service {
                name = kubernetes_service.nextcloud_tailscale.metadata[0].name

                port {
                  number = kubernetes_service.nextcloud_tailscale.spec[0].port[0].port
                }
              }
            }
          }
        }
      }
    }
  }
}
#endregion
