# Security — haikus

## What's Wired

This directory contains security guidance and configuration for the haikus project (Django 6 backend, React 19 + Vite frontend).

### Baseline Posture

| Layer | Control | Status |
|-------|---------|--------|
| Backend | Django `SecurityMiddleware` | Enabled by default |
| Backend | CSRF protection | Enabled by default |
| Backend | CORS via `django-cors-headers` | Configured by backend agent |
| Backend | `SECURE_*` production settings | Documented in checklist |
| Backend | Rate limiting (`django-ratelimit==4.1.0`) | Recommended |
| Backend | CSP via `django-csp==4.0` | Recommended |
| Frontend | React auto-escaping (XSS prevention) | Built-in |
| Frontend | CSP policy | Documented |
| Infra | Security headers (nginx/reverse proxy) | `headers.conf` provided |
| CI | `pip-audit` + `npm audit` | `scripts/security-scan.sh` |

### Files in This Directory

| File | Purpose |
|------|---------|
| `django-security-checklist.md` | Production hardening checklist for Django 6 |
| `csp.md` | Content Security Policy guidance for the React frontend |
| `dependency-scanning.md` | How to audit Python and Node dependencies |
| `secrets-management.md` | `.env` handling, AWS Secrets Manager, rotation |
| `owasp-top-10.md` | How this stack maps to OWASP Top 10 (2021) |
| `headers.conf` | Nginx snippet with security response headers |

### Scripts

| File | Purpose |
|------|---------|
| `scripts/security-scan.sh` | Runs `pip-audit` and `npm audit` against backend/frontend |

## Quick Start

Run the security scan:

```bash
./scripts/security-scan.sh
```

Review the Django checklist before deploying to production:

```bash
python manage.py check --deploy
```
