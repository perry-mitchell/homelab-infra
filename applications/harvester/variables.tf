variable "adventurelog_django_admin" {
  type = object({
    email    = string
    password = string
    username = string
  })
}

variable "arc_github_pat" {
  description = "GitHub PAT used by ARC to register ephemeral runners for infersec CI"
  type        = string
  sensitive   = true
}

variable "arc_repository" {
  description = "GitHub repository that ARC registers runners against (owner/repo)"
  type        = string
}

variable "cluster_name" {
  default = "torrens"
  type    = string
}

variable "drone_ci" {
  type = object({
    github_client_id     = string
    github_client_secret = string
    rpc_secret           = string
    admin_user           = string
  })
  sensitive = true
}

variable "db_mariadb_root" {
  type      = string
  sensitive = true
}

variable "db_postgres_root" {
  type      = string
  sensitive = true
}

variable "db_postgres_pgvecto_rs_root" {
  type      = string
  sensitive = true
}

variable "db_redis_root" {
  type      = string
  sensitive = true
}

variable "gbrain" {
  type = object({
    embedding_dimensions  = number
    embedding_model       = string
    infersec_api_base_url = string
    infersec_api_key      = string
  })
  sensitive = true
}

variable "gitsave" {
  type = object({
    encryption_secret = string
    jwt               = string
  })
}

variable "healthchecks_email" {
  type = object({
    from     = string
    host     = string
    password = string
    port     = number
    tls      = bool
    user     = string
  })
}

variable "herdr_ssh_public_keys" {
  type = list(string)
}

variable "herdr_infersec_api_key" {
  type      = string
  sensitive = true
  default   = ""
}

variable "hermes" {
  type = object({
    dashboard_password = string
    dashboard_secret   = string
    dashboard_username = string
  })
  sensitive = true
}

variable "homepage_seoai" {
  type = list(object({
    name = string
    href = string
    icon = optional(string)
  }))
}

variable "infersec" {
  type = object({
    license_key    = string
    master_key     = string
    public_url     = string
    session_secret = string
  })
  sensitive = true
}

variable "infersec_email" {
  type = object({
    from_address = string
    from_name    = string
    host         = string
    password     = string
    port         = number
    secure       = bool
    user         = string
  })
  sensitive = true
}

variable "kimai_admin" {
  type = object({
    email    = string
    password = string
  })
  sensitive = true
}

variable "kodus_github_app" {
  description = "GitHub App credentials for Kodus code review (webhook: https://kodus.<domain>/github/webhook, callback: https://kodus.<domain>/api/auth/callback/github)"
  type = object({
    app_id        = string
    client_id     = string
    client_secret = string
    install_url   = string
    private_key   = string
  })
  sensitive = true
}

variable "kodus_github_oauth" {
  description = "GitHub OAuth app credentials for Kodus sign-in (callback: https://kodus.<domain>/api/auth/callback/github)"
  type = object({
    client_id     = string
    client_secret = string
  })
  sensitive = true
}

variable "kopia_admin" {
  type = object({
    password = string
    username = string
  })
  sensitive = true
}

variable "letsencrypt_email" {
  description = "Email for Let's Encrypt certificate notifications"
  type        = string
}

variable "longhorn_storage_class" {
  type    = string
  default = "harvester-longhorn"
}

variable "mcp_caldav" {
  type = object({
    pass = string
    user = string
  })
  sensitive = true
}

variable "mcp_ebay" {
  type = object({
    client_id     = string
    client_secret = string
  })
  sensitive = true
}

variable "mcp_email" {
  type = list(object({
    email        = string
    app_password = string
    type         = string
    imap_host    = optional(string, "")
  }))
  sensitive = true
}

variable "model_registry" {
  description = "Credentials for the model.delivery registry. admin_token is the registry's own admin token (MODELCTL_TOKEN for modelctl and the web UI); hf_token is a Hugging Face read token used to mirror private or gated repositories, empty mirrors public repositories only"
  type = object({
    admin_token = string
    hf_token    = optional(string, "")
  })
  sensitive = true
}

variable "network_cidrs" {
  type = set(string)
}

variable "nextcloud_auth" {
  type = object({
    username = string
    password = string
  })
  sensitive = true
}

variable "nfs_storage" {
  type = map(object({
    export       = string
    host         = string
    path_pattern = string
  }))
}

variable "opencode_ssh_public_keys" {
  type = list(string)
}

variable "paperless_auth" {
  type = object({
    admin_mail     = string
    admin_password = string
    admin_user     = string
  })
  sensitive = true
}

variable "pal1_server_name" {
  description = "Name of the pal1 Palworld server as shown in the community server browser"
  default     = "Perry & Friends"
  type        = string
}

variable "pal1_server_password" {
  description = "Optional password players must enter to join the pal1 Palworld server. Leave empty for none (required for the Steam community listing)."
  default     = ""
  sensitive   = true
  type        = string
}

variable "public_domain" {
  type = string
}

variable "radicale_users" {
  type = map(string)
}

variable "state_encryption_passphrase" {
  type      = string
  sensitive = true
}

variable "tailscale_container_auth" {
  type      = string
  sensitive = true
}

variable "tailscale_oauth" {
  type = object({
    client_id     = string
    client_secret = string
  })
  sensitive = true
}

variable "tailscale_tailnet" {
  type = string
}

variable "tailscale_vm_auth_key" {
  type      = string
  sensitive = true
  default   = ""
}

variable "unraid_url" {
  type = string
}

variable "vpn_provider" {
  type = object({
    endpoint_ip      = string
    endpoint_port    = number
    inbound_ports    = list(number)
    provider         = string
    server_hostnames = list(string)
    username         = string
    password         = string
  })
  sensitive = true
}

variable "webtrees_admin" {
  type = object({
    email    = string
    name     = string
    password = string
    username = string
  })
  sensitive = true
}
