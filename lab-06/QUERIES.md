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
- integration: 0.0167 errors per second (last value), the peak was 0.033
- prod: 0.0167 errors per second (last value), the peak was 0.03

I opened `/boom` a few times on each environment (5 times in a script), so the error rate is not zero. 0.0167 is about 5 errors in 5 minutes. Later the old errors leave the 5 minute window and the rate goes back to 0.

## 2. p95 latency by environment

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="sofiiatsymbaliuk25-boop"}[5m])))
```

What it asks: 95 out of 100 requests were faster than this time (in seconds).
I used p95 and not the average, because the average hides the slow requests.

What it returned:
- integration: 0.00475 seconds
- prod: 0.00475 seconds

Both numbers are the same, but this is not a real result. All my requests were faster than the first bucket (5 ms), so p95 is just 95% of that bucket (0.005 * 0.95). With my buckets I cannot tell which environment is faster. I would need smaller buckets, for example 0.5 ms and 1 ms.

## 3. My own question: which environment gets more requests, and on which route?

```promql
sum by (env, route) (rate(app_requests_total{student="sofiiatsymbaliuk25-boop"}[5m]))
```

What it returned (the highest value during my tests, because the 5 minute window moves):
- integration: /cats = 0.333, /health = 0.204, /boom = 0.033, the other routes (/ready, /version, /whoami) = 0
- prod: /cats = 0.178, /health = 0.18, /boom = 0.03, the other routes = 0

The environments are different because integration got more of my test requests: /cats was 0.333 req/s there and 0.178 on prod. I sent the test script to both, but I also tested integration by hand more often.