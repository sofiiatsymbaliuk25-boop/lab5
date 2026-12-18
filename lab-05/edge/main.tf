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
variable "port" { type = number }
variable "bind_ip" {
  type    = string
  default = "127.0.0.1"
}

provider "docker" {
  host = var.docker_host
}

resource "docker_network" "edge" {
  name = "catshop-edge"
}

locals {
  nginx_conf = <<-NGINX
    resolver 127.0.0.11 valid=5s ipv6=off;

    server {
      listen 80;

      location = /health {
        default_type text/plain;
        return 200 "ok\n";
      }

      location /integration/ {
        set $up http://integration-proxy:80;
        rewrite ^/integration/(.*)$ /$1 break;
        proxy_pass $up;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Request-ID $request_id;
      }

      location /prod/ {
        set $up http://prod-proxy:80;
        rewrite ^/prod/(.*)$ /$1 break;
        proxy_pass $up;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Request-ID $request_id;
      }
    }
  NGINX
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "edge" {
  name    = "edge"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.edge.name
  }

  ports {
    internal = 80
    external = var.port
    ip       = var.bind_ip
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = local.nginx_conf
  }
}

output "edge_network" {
  value = docker_network.edge.name
}
