# Haikus — Monitoring & Observability

## Overview

| Concern          | Tool    | Where                          |
|------------------|---------|--------------------------------|
| Observability    | Datadog | Backend (ddtrace 4.7.0)        |
| Error Tracking   | Sentry  | Backend (sentry-sdk 2.58.0), Frontend (@sentry/react 10.48.0) |

The backend and frontend agents handle SDK initialization in their own source code. This directory contains the supporting configuration: Datadog Agent config, sample dashboards, Sentry setup guide, and alerting recommendations.

## Architecture

```
┌──────────┐   traces/metrics   ┌─────────────────┐   ────►  Datadog
│  Django   │ ────────────────► │  Datadog Agent   │
│  Backend  │                   │  (docker sidecar)│
└──────────┘                   └─────────────────┘
     │
     │ errors
     ▼
   Sentry

┌──────────┐   errors
│  React   │ ──────────────────────────────────────►  Sentry
│ Frontend │
└──────────┘
```

## Environment Variables

Set these in your root `.env` file (see `.env.example`):

| Variable           | Purpose                                   | Required |
|--------------------|-------------------------------------------|----------|
| `DD_API_KEY`       | Datadog API key for the Agent             | Yes      |
| `DD_SITE`          | Datadog region (e.g. `datadoghq.com`)     | Yes      |
| `DD_SERVICE`       | Service name reported to Datadog          | Yes      |
| `DD_ENV`           | Environment tag (`development`, `staging`, `production`) | Yes |
| `SENTRY_DSN`       | Backend Sentry DSN                        | Yes      |
| `VITE_SENTRY_DSN`  | Frontend Sentry DSN (exposed to Vite)     | Yes      |

## Running the Datadog Agent Locally

Use the monitoring compose overlay:

```bash
docker compose -f docker-compose.monitoring.yml up -d
```

This starts the Datadog Agent container, which collects traces and metrics from the Django backend running via `ddtrace-run`.

## Files in This Directory

```
monitoring/
├── README.md                         # This file
├── datadog/
│   ├── datadog.yaml                  # Datadog Agent config (mounted into container)
│   └── dashboards/
│       └── haikus.json               # Sample Datadog dashboard definition
├── sentry/
│   └── sentry-setup.md              # Walkthrough: creating Sentry projects + DSNs
└── alerts/
    └── alerts.md                     # Recommended alert rules
```
