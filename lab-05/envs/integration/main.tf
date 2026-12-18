terraform {
  required_version = ">= 1.6.0"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
  }
  
  backend "http" {
    lock_method    = "POST"
    unlock_method  = "DELETE"
    retry_wait_min = 5
  }
}

variable "docker_host" { type = string }
variable "image" { type = string }
variable "db_password" {
  type      = string
  sensitive = true
}
variable "app_secret" {
  type      = string
  sensitive = true
}
variable "cat_greeting" { type = string }
variable "ghcr_user" {
  type    = string
  default = ""
}
variable "ghcr_token" {
  type      = string
  default   = ""
  sensitive = true
}

provider "docker" {
  host = var.docker_host
  registry_auth {
    address  = "ghcr.io"
    username = var.ghcr_user
    password = var.ghcr_token
  }
}

module "stack" {
  source       = "../../modules/stack"
  env_name     = "integration"
  image        = var.image
  db_password  = var.db_password
  app_secret   = var.app_secret
  cat_greeting = var.cat_greeting
  ghcr_user    = var.ghcr_user
  ghcr_token   = var.ghcr_token
}

output "config_fingerprint" {
  value = module.stack.config_fingerprint
}
