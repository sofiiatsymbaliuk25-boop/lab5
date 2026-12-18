terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.2"
    }
  }
}

locals {
  db_host      = "${var.env_name}-db"
  database_url = "postgresql://catshop:${urlencode(var.db_password)}@${local.db_host}:5432/catshop"
  app_names    = [for i in range(var.replicas) : "${var.env_name}-app-${i}"]
  digest       = element(split("@", var.image), 1)

  proxy_conf = <<-NGINX
    upstream app {
      %{for n in local.app_names~}
      server ${n}:8080;
      %{endfor~}
    }
    server {
      listen 80;
      location / {
        proxy_pass http://app;
        proxy_set_header Host $host;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Request-ID $request_id;
      }
    }
  NGINX
}

# Each environment has its OWN network: integration's database is not
# resolvable from prod's app (docker DNS only works inside a shared network).
resource "docker_network" "env" {
  name = "${var.env_name}-net"
}

resource "docker_volume" "pg" {
  name = "${var.env_name}-pgdata"
}

resource "docker_image" "postgres" {
  name         = "postgres:16-alpine"
  keep_locally = true
}

resource "docker_container" "db" {
  name    = local.db_host
  image   = docker_image.postgres.image_id
  restart = "unless-stopped"

  env = [
    "POSTGRES_USER=catshop",
    "POSTGRES_DB=catshop",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  networks_advanced {
    name = docker_network.env.name
  }

  volumes {
    volume_name    = docker_volume.pg.name
    container_path = "/var/lib/postgresql/data"
  }
}

# The SAME bytes in every environment: referenced by digest, never built here.
resource "docker_image" "app" {
  name         = var.image
  keep_locally = true
}

# TWO copies from ONE resource.
resource "docker_container" "app" {
  count   = var.replicas
  name    = local.app_names[count.index]
  image   = docker_image.app.image_id
  restart = "unless-stopped"

  env = [
    "APP_ENV=${var.env_name}",
    "INSTANCE_ID=${local.app_names[count.index]}",
    "LOG_LEVEL=${var.log_level}",
    "CAT_GREETING=${var.cat_greeting}",
    "CATS_PER_PAGE=${var.cats_per_page}",
    "APP_SECRET=${var.app_secret}",
    "DATABASE_URL=${local.database_url}",
    "IMAGE_DIGEST=${local.digest}",
  ]

  networks_advanced {
    name = docker_network.env.name
  }

  depends_on = [docker_container.db]
}

resource "docker_image" "nginx" {
  name         = "nginx:1.27-alpine"
  keep_locally = true
}

resource "docker_container" "proxy" {
  name    = "${var.env_name}-proxy"
  image   = docker_image.nginx.image_id
  restart = "unless-stopped"

  networks_advanced {
    name = docker_network.env.name
  }
  # Joins the front door's network under a stable name the edge routes to.
  networks_advanced {
    name    = var.edge_network
    aliases = ["${var.env_name}-proxy"]
  }

  upload {
    file    = "/etc/nginx/conf.d/default.conf"
    content = local.proxy_conf
  }

  depends_on = [docker_container.app]
  # NO ports block: nothing in an environment is published.
}
