# OWASP Top 10 (2021) — Stack Coverage

How the haikus stack (Django 6 + React 19) addresses each category.

## A01:2021 — Broken Access Control

| Control | Coverage |
|---------|----------|
| Django's permission system (`@login_required`, `@permission_required`) | Built-in |
| CSRF protection via middleware | Enabled by default |
| `X_FRAME_OPTIONS = "DENY"` | Set in settings |
| CORS restricted to specific origins | Configured by backend agent |

**Action**: Ensure every view that mutates data requires authentication and appropriate permissions.

## A02:2021 — Cryptographic Failures

| Control | Coverage |
|---------|----------|
| HTTPS enforced via `SECURE_SSL_REDIRECT` | Production setting |
| HSTS enabled | Production setting |
| Passwords hashed with PBKDF2 (Django default) or Argon2 | Built-in |
| Database connections over TLS | `sslmode=require` |

**Action**: Never store secrets in code. Use environment variables or AWS Secrets Manager. See `secrets-management.md`.

## A03:2021 — Injection

| Control | Coverage |
|---------|----------|
| Django ORM parameterizes all queries | Built-in |
| React auto-escapes rendered content (XSS) | Built-in |
| Template auto-escaping in Django templates | Built-in |

**Action**: Avoid `raw()` queries and `|safe` template filter. Never use `dangerouslySetInnerHTML` in React without sanitizing input first.

## A04:2021 — Insecure Design

| Control | Coverage |
|---------|----------|
| Rate limiting on auth endpoints | `django-ratelimit` recommended |
| Input validation via Django forms/serializers | Built-in patterns |

**Action**: Apply rate limiting to login, registration, and password reset endpoints. Validate all input server-side regardless of frontend validation.

## A05:2021 — Security Misconfiguration

| Control | Coverage |
|---------|----------|
| `DEBUG = False` in production | Checklist item |
| `ALLOWED_HOSTS` restricted | Checklist item |
| Security headers via middleware/nginx | `headers.conf` provided |
| `python manage.py check --deploy` | Catches common misconfigs |

**Action**: Run `check --deploy` before every production release. Review `django-security-checklist.md`.

## A06:2021 — Vulnerable and Outdated Components

| Control | Coverage |
|---------|----------|
| `pip-audit` for Python | In `security-scan.sh` |
| `npm audit` for Node | In `security-scan.sh` |
| Dependabot / Snyk | Documented in `dependency-scanning.md` |

**Action**: Run `./scripts/security-scan.sh` in CI. Enable Dependabot for automated PRs.

## A07:2021 — Identification and Authentication Failures

| Control | Coverage |
|---------|----------|
| Django's auth system with password validators | Built-in |
| Session cookie flags (`Secure`, `HttpOnly`, `SameSite`) | Production settings |
| Brute force protection via rate limiting | `django-ratelimit` |

**Action**: Configure password validators with minimum length of 10+. Set session timeout. Use MFA for admin accounts.

## A08:2021 — Software and Data Integrity Failures

| Control | Coverage |
|---------|----------|
| Subresource Integrity (SRI) for CDN scripts | Add `integrity` attributes if using CDN |
| CI pipeline integrity | Use pinned action versions in GitHub Actions |
| `pip-audit` / `npm audit` in CI | Catches tampered packages |

**Action**: Pin dependency versions. Verify package checksums. Use lockfiles (`package-lock.json`, `requirements.txt` with hashes).

## A09:2021 — Security Logging and Monitoring Failures

| Control | Coverage |
|---------|----------|
| Django `django.security` logger | Built-in |
| Failed login attempt logging | Configure in Django logging |
| CSP violation reporting | `report-uri` directive in CSP |

**Action**: Configure structured logging. Forward security events to a monitoring service. Set up alerts for repeated auth failures.

## A10:2021 — Server-Side Request Forgery (SSRF)

| Control | Coverage |
|---------|----------|
| Django does not make outbound requests by default | N/A unless added |
| Input validation on URLs | Must be implemented if accepting URLs |

**Action**: If the application fetches user-supplied URLs, validate against an allowlist of domains and block private IP ranges.
