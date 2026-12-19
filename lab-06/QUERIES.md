# Lab 6 queries

Student: sofiiatsymbaliuk25-boop
Run on: https://grizik.tech/obs/vmui/

I always use `sum by (...)`. Each environment has two copies, and every copy
counts only its own requests. Without `sum` I would see two numbers and
neither would be the real one.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="sofiiatsymbaliuk25-boop"}[5m]))
```

What it asks: how many 5xx errors per second each environment had in the last 5 minutes.

What it returned:
- integration: TODO
- prod: TODO

I opened `/boom` once on each environment, so the number is not zero. TODO: change this line if you did it differently.

## 2. p95 latency by environment

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="sofiiatsymbaliuk25-boop"}[5m])))
```

What it asks: 95 out of 100 requests were faster than this time (in seconds).
I used p95 and not the average, because the average hides the slow requests.

What it returned:
- integration: TODO seconds
- prod: TODO seconds

The value can only be as exact as my buckets (0.005, 0.01, 0.025 ... 2.5 s).
TODO: one sentence, is the difference between the environments real or just the bucket size?

## 3. My own question: which environment gets more requests, and on which route?

```promql
sum by (env, route) (rate(app_requests_total{student="sofiiatsymbaliuk25-boop"}[5m]))
```

What it returned:
- integration: TODO (for example /cats = ..., /health = ...)
- prod: TODO

The two environments are different because: TODO (one sentence, for example
I sent my test requests mostly to integration, so prod got almost no traffic).