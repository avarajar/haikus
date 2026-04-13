# Secrets Management

## .env Handling

### Rules

1. Never commit `.env` files to version control.
2. Always include `.env` in `.gitignore`.
3. Provide a `.env.example` with placeholder values (no real secrets).
4. Load secrets from environment variables at runtime, never hardcode them.

### Django Pattern

```python
import os

SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]
DATABASE_URL = os.environ["DATABASE_URL"]
```

Or use `django-environ` / `python-decouple` for convenience:

```python
import environ
env = environ.Env()
environ.Env.read_env()  # reads .env file

SECRET_KEY = env("DJANGO_SECRET_KEY")
```

### Frontend

Vite exposes env vars prefixed with `VITE_`:

```
VITE_API_URL=http://localhost:8000/api
```

These are embedded at build time and visible in client code. Never put secrets in `VITE_*` variables.

## Git Hooks — Prevent Accidental Secret Commits

### detect-secrets (pre-commit)

```bash
pip install detect-secrets
detect-secrets scan > .secrets.baseline
```

Add to `.pre-commit-config.yaml`:

```yaml
- repo: https://github.com/Yelp/detect-secrets
  rev: v1.5.0
  hooks:
    - id: detect-secrets
      args: ['--baseline', '.secrets.baseline']
```

### gitleaks (CI)

```yaml
- name: Gitleaks
  uses: gitleaks/gitleaks-action@v2
  env:
    GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}
```

## AWS Secrets Manager (for App Runner / Production)

### Storing a Secret

```bash
aws secretsmanager create-secret \
  --name haikus/production/django-secret-key \
  --secret-string "your-secret-value"
```

### Retrieving in Application

```python
import boto3
import json

def get_secret(secret_name: str, region: str = "us-east-1") -> str:
    client = boto3.client("secretsmanager", region_name=region)
    response = client.get_secret_value(SecretId=secret_name)
    return response["SecretString"]

# Usage
SECRET_KEY = get_secret("haikus/production/django-secret-key")
```

### App Runner Integration

In your App Runner service configuration, reference secrets from Secrets Manager:

```yaml
# apprunner.yaml
runtime-environment-secrets:
  DJANGO_SECRET_KEY: "arn:aws:secretsmanager:us-east-1:123456789:secret:haikus/production/django-secret-key"
  DATABASE_PASSWORD: "arn:aws:secretsmanager:us-east-1:123456789:secret:haikus/production/db-password"
```

## Secret Rotation

### Principles

1. Rotate secrets on a schedule (90 days minimum for production).
2. Use AWS Secrets Manager's built-in rotation for RDS credentials.
3. After rotation, redeploy the application to pick up new values.

### AWS Automatic Rotation (RDS example)

```bash
aws secretsmanager rotate-secret \
  --secret-id haikus/production/db-password \
  --rotation-lambda-arn arn:aws:lambda:us-east-1:123456789:function:SecretsManagerRotation \
  --rotation-rules AutomaticallyAfterDays=90
```

### Manual Rotation Checklist

- [ ] Generate new secret value
- [ ] Update the secret in AWS Secrets Manager (or `.env` for non-cloud)
- [ ] Redeploy the application
- [ ] Verify the application starts and connects successfully
- [ ] Revoke / delete the old secret value
- [ ] Update `.secrets.baseline` if the format changed

## What Goes Where

| Secret | Local dev | Production |
|--------|-----------|------------|
| `DJANGO_SECRET_KEY` | `.env` | AWS Secrets Manager |
| `DATABASE_URL` | `.env` | AWS Secrets Manager |
| API keys (third-party) | `.env` | AWS Secrets Manager |
| `VITE_API_URL` | `.env` | Build-time env var (not a secret) |
