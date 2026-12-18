locals {
  # Mirrors app.py: fingerprint = sha256(value)[:12]; config = sha256(json, sorted keys)[:16].
  # APP_ENV is deliberately NOT in it. jsonencode sorts keys and is compact, like
  # json.dumps(sort_keys=True, separators=(",", ":")).
  fp_secret = substr(sha256(var.app_secret), 0, 12)
  fp_db     = substr(sha256(local.database_url), 0, 12)
  config_material = jsonencode({
    log_level     = var.log_level
    cat_greeting  = var.cat_greeting
    cats_per_page = var.cats_per_page
    app_secret    = local.fp_secret
    database      = local.fp_db
  })
}

# Terraform refuses to print a value derived from a sensitive input: it can't
# know whether the derivation leaks. A sha256 truncated to 16 hex chars is
# one-way, so saying nonsensitive() is honest. (Caveat: a LOW-entropy secret
# could still be brute-forced from its hash, so the secrets must be long and random.)
output "config_fingerprint" {
  value = nonsensitive(substr(sha256(local.config_material), 0, 16))
}

output "app_containers" {
  value = [for c in docker_container.app : c.name]
}
