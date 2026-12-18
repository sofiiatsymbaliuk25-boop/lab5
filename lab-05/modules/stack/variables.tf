variable "env_name" { type = string }

variable "image" {
  type        = string
  description = "Image reference BY DIGEST: ghcr.io/<owner>/<repo>/catshop@sha256:..."
  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.image))
    error_message = "image must be pinned by digest (…@sha256:<64 hex>), not by tag."
  }
}

variable "edge_network" {
  type    = string
  default = "catshop-edge"
}

variable "replicas" {
  type    = number
  default = 2
}

variable "db_password" {
  type      = string
  sensitive = true
}
variable "app_secret" {
  type      = string
  sensitive = true
}

variable "cat_greeting" { type = string }
variable "log_level" {
  type    = string
  default = "info"
}
variable "cats_per_page" {
  type    = number
  default = 3
}

variable "ghcr_user" {
  type    = string
  default = ""
}
variable "ghcr_token" {
  type      = string
  default   = ""
  sensitive = true
}
