# Sentry Setup Walkthrough

This guide covers creating Sentry projects for both the Django backend and the React frontend, and wiring the DSNs into the application.

## Versions

| Component        | Package               | Version   |
|------------------|-----------------------|-----------|
| Backend (Django) | `sentry-sdk`          | 2.58.0    |
| Frontend (React) | `@sentry/react`       | 10.48.0   |

## 1. Create a Sentry Organization (if needed)

1. Go to [sentry.io](https://sentry.io) and sign up or log in.
2. Create an organization (e.g. `haikus-team`), or use an existing one.

## 2. Create the Backend Project

1. In Sentry, click **Projects > Create Project**.
2. Select **Django** as the platform.
3. Name the project `haikus-backend`.
4. After creation, Sentry shows a **DSN** on the setup page. Copy it.
5. Paste the DSN into your root `.env` file:

```env
SENTRY_DSN=https://examplePublicKey@o0.ingest.sentry.io/0
```

The backend agent has already wired `sentry_sdk.init()` in the Django settings to read this variable.

## 3. Create the Frontend Project

1. In Sentry, click **Projects > Create Project**.
2. Select **React** as the platform.
3. Name the project `haikus-frontend`.
4. Copy the DSN from the setup page.
5. Paste it into your root `.env` file:

```env
VITE_SENTRY_DSN=https://examplePublicKey@o0.ingest.sentry.io/1
```

The frontend agent has already wired `Sentry.init()` in the React entry point to read `import.meta.env.VITE_SENTRY_DSN`.

## 4. Configure Environment Tags

Both SDKs are configured to read `SENTRY_ENVIRONMENT` (backend) and `VITE_SENTRY_DSN` includes the environment via the init config. Set the environment so you can filter events:

```env
SENTRY_ENVIRONMENT=development
```

In production, set this to `production`.

## 5. Recommended Sentry Project Settings

Apply these in the Sentry web UI for each project:

### Rate Limiting
- Set a rate limit of **1000 events/hour** for development projects to avoid burning quota.

### Alerts (via Sentry UI)
- **New Issue Alert**: notify on first occurrence of a new error (default, keep enabled).
- **Spike Alert**: alert when error volume exceeds 10x the rolling average over 1 hour.
- **Performance Alert**: alert when p95 transaction duration exceeds 2 seconds.

### Source Maps (Frontend)
Upload source maps during the Vite build step for readable stack traces:

```bash
npx @sentry/cli releases files <VERSION> upload-sourcemaps ./dist
```

Or use the `@sentry/vite-plugin` in `vite.config.ts` to automate uploads.

### Release Tracking
Tag releases with git commit SHAs so Sentry can correlate deploys with errors:

```env
SENTRY_RELEASE=$(git rev-parse --short HEAD)
```

## 6. Verifying the Integration

### Backend
```bash
# Trigger a test error
python -c "
import django; django.setup()
from sentry_sdk import capture_message
capture_message('Haikus backend test event')
"
```

Check the `haikus-backend` project in Sentry for the test event.

### Frontend
Add a temporary button in any React component:

```tsx
<button onClick={() => { throw new Error("Haikus frontend test error"); }}>
  Test Sentry
</button>
```

Check the `haikus-frontend` project in Sentry for the error.
