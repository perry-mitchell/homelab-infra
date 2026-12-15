variable "cluster_name" {
  type = string
}

variable "containers" {
  type = map(object({
    args         = optional(list(string), null)
    capabilities = optional(set(string), null)
    command      = optional(list(string), null)
    environment  = optional(map(string), {})
    fs_group     = optional(number, null)
    hostname     = optional(string, null)
    host_mounts = optional(map(object({
      host_path  = string
      mount_path = string
      type       = optional(string, "Directory")
    })), {})
    privileged = optional(bool, false)
    image = object({
      tag = string
      uri = string
    })
    liveness_probe = optional(object({
      failure_threshold     = optional(number, null)
      initial_delay_seconds = optional(number, null)
      period_seconds        = optional(number, null)
      success_threshold     = optional(number, null)
      timeout_seconds       = optional(number, null)
      exec_command          = optional(list(string), null)
    }), null)
    longhorn_mounts = optional(map(object({
      container_path  = string
      storage_request = string
    })), {})
    nfs_mounts = optional(map(object({
      create_subdir   = bool
      container_path  = string
      nfs_export      = string
      nfs_server      = string
      read_only       = optional(bool, false)
      storage_request = optional(string, "50Gi")
    })), {})
    ports = optional(list(object({
      container         = number
      internal_hostname = optional(string, null)
      node_port         = optional(number, null)
      protocol          = optional(string, "TCP")
      public_access = optional(object({
        cluster_ip    = optional(string, null)
        hostname      = string
        ingress_class = optional(string, null)
      }), null)
      service            = number
      tailscale_hostname = optional(string, null)
    })), [])
    resources = optional(object({
      cpu_request    = optional(string, null)
      cpu_limit      = optional(string, null)
      memory_request = optional(string, null)
      memory_limit   = optional(string, null)
    }), null)
    restart_policy = optional(string, null)
    run_as = optional(object({
      user  = number
      group = number
    }), null)
    static_mounts        = optional(map(string), {})
    binary_static_mounts = optional(map(string), {})
  }))
}

variable "nfs_mount_options" {
  description = "NFS mount options for nfs_mounts volumes. The default is the lenient soft mount; use a hard mount (\"hard\", \"proto=tcp\", ...) for volumes holding databases, where a soft-mount I/O error would corrupt data"
  type        = list(string)
  default     = ["soft", "retrans=3", "timeo=30"]
}

variable "longhorn_storage_class" {
  type = string
}

variable "name" {
  type = string
}

variable "namespace" {
  type = string
}

variable "node_selector" {
  description = "Pin pods to nodes matching these labels (e.g. the node a USB device is attached to)"
  type        = map(string)
  default     = {}
}

variable "service_account_name" {
  type    = string
  default = null
}

variable "replicas" {
  type    = number
  default = 1
}

variable "one_pod_per_node" {
  description = "Spread replicas across nodes using required pod anti-affinity (at most one pod per node)"
  type        = bool
  default     = false
}

variable "public_ingress_class" {
  type    = string
  default = "nginx-public"
}
