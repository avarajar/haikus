# Recommended Alerts

Alerts for the Haikus project, organized by tool. Configure these in Datadog and Sentry respectively.

---

## Datadog Monitors

### 1. Error Rate Spike

Fires when the 5xx error rate exceeds 5% of total requests over a 5-minute window.

```yaml
name: "[haikus] High 5xx Error Rate"
type: metric alert
query: >
  sum(last_5m):
    sum:trace.django.request.errors{service:haikus,env:production}.as_count()
    /
    sum:trace.django.request.hits{service:haikus,env:production}.as_count()
    * 100 > 5
message: |
  5xx error rate is above 5% for the past 5 minutes.
  Check recent deployments and application logs.
  @slack-haikus-alerts
thresholds:
  critical: 5
  warning: 2
notify_no_data: false
renotify_interval: 30
```

### 2. P95 Latency Threshold

Fires when p95 request duration exceeds 1 second over a 5-minute window.

```yaml
name: "[haikus] High P95 Latency"
type: metric alert
query: >
  percentile(last_5m):
    p95:trace.django.request.duration{service:haikus,env:production} > 1
message: |
  P95 latency is above 1 second. Investigate slow queries or upstream services.
  @slack-haikus-alerts
thresholds:
  critical: 1.0
  warning: 0.75
notify_no_data: false
renotify_interval: 30
```

### 3. PostgreSQL Down

Fires when the Postgres integration stops reporting for more than 2 minutes.

```yaml
name: "[haikus] PostgreSQL Unreachable"
type: service check
query: >
  "postgres.can_connect".over("service:haikus,env:production").by("host").last(3).count_by_status()
message: |
  PostgreSQL is unreachable. The database health check has failed 3 consecutive times.
  @pagerduty-haikus
thresholds:
  critical: 3
notify_no_data: true
no_data_timeframe: 5
```

### 4. Redis Down

Fires when the Redis integration stops reporting for more than 2 minutes.

```yaml
name: "[haikus] Redis Unreachable"
type: service check
query: >
  "redis.can_connect".over("service:haikus,env:production").by("host").last(3).count_by_status()
message: |
  Redis is unreachable. Cache and session operations will fail.
  @pagerduty-haikus
thresholds:
  critical: 3
notify_no_data: true
no_data_timeframe: 5
```

### 5. High Memory Usage

Fires when container memory exceeds 85%.

```yaml
name: "[haikus] High Memory Usage"
type: metric alert
query: >
  avg(last_5m):avg:docker.mem.in_use{service:haikus,env:production} by {container_name} > 85
message: |
  Container memory usage is above 85%. Risk of OOM kill.
  @slack-haikus-alerts
thresholds:
  critical: 85
  warning: 75
```

---

## Sentry Alerts

Configure these in the Sentry web UI under each project's **Alerts** tab.

### 1. New Issue (Default)

- **Trigger**: first occurrence of a previously unseen error.
- **Action**: send notification to the team Slack channel.
- Enabled by default on project creation. Keep it on.

### 2. Error Volume Spike

- **Trigger**: error count exceeds 10x the rolling 1-hour average.
- **Window**: 10 minutes.
- **Action**: Slack notification + PagerDuty escalation.

### 3. Performance Regression

- **Trigger**: p95 transaction duration for any endpoint exceeds 2 seconds.
- **Window**: 15 minutes.
- **Action**: Slack notification.

### 4. Unhandled Error Rate

- **Trigger**: unhandled errors exceed 20 events in a 5-minute window.
- **Action**: Slack notification + PagerDuty if sustained for 15 minutes.
