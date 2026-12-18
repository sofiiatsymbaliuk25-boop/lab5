# Promotion record

| | value |
|---|---|
| image digest | `sha256:<PASTE>` |
| integration deployment URL | `https://github.com/<login>/<repo>/deployments/integration` → https://grizik.tech/<login>/integration/ |
| prod deployment URL | `https://github.com/<login>/<repo>/deployments/prod` → https://grizik.tech/<login>/prod/ |
| run that deployed them | https://github.com/<login>/<repo>/actions/runs/<RUN_ID> |

Same digest in both: `curl .../integration/version` and `curl .../prod/version` return the same `digest`.