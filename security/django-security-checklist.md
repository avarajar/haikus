# Django 6 Production Security Checklist

Run `python manage.py check --deploy` to catch common misconfigurations automatically.

## SECURE_* Settings

Add these to your production settings (e.g., `settings/production.py` or gated behind `DEBUG = False`):

```python
# Redirect all HTTP to HTTPS
SECURE_SSL_REDIRECT = True

# HSTS — tell browsers to only use HTTPS for this domain
SECURE_HSTS_SECONDS = 31536000        # 1 year
SECURE_HSTS_INCLUDE_SUBDOMAINS = True
SECURE_HSTS_PRELOAD = True

# Prevent MIME-type sniffing
SECURE_CONTENT_TYPE_NOSNIFF = True

# Set the Referrer-Policy header
SECURE_REFERRER_POLICY = "strict-origin-when-cross-origin"

# Cross-origin opener policy
SECURE_CROSS_ORIGIN_OPENER_POLICY = "same-origin"
```

## CSRF

```python
# Use HTTPS-only CSRF cookie in production
CSRF_COOKIE_SECURE = True
CSRF_COOKIE_HTTPONLY = True

# Trusted origins for CSRF (match your production domain)
CSRF_TRUSTED_ORIGINS = [
    "https://your-production-domain.com",
]
```

## Session / Cookie Flags

```python
SESSION_COOKIE_SECURE = True
SESSION_COOKIE_HTTPONLY = True
SESSION_COOKIE_SAMESITE = "Lax"
SESSION_COOKIE_AGE = 1209600  # 2 weeks in seconds

CSRF_COOKIE_SECURE = True
CSRF_COOKIE_SAMESITE = "Lax"
```

## Allowed Hosts

```python
# Never use ['*'] in production
ALLOWED_HOSTS = [
    "your-production-domain.com",
    "www.your-production-domain.com",
]
```

## X-Frame-Options

```python
X_FRAME_OPTIONS = "DENY"
```

## Debug and Secret Key

```python
# NEVER enable debug in production
DEBUG = False

# Load from environment, never hardcode
SECRET_KEY = os.environ["DJANGO_SECRET_KEY"]
```

## Rate Limiting

Install `django-ratelimit==4.1.0` and apply decorators to views:

```python
from django_ratelimit.decorators import ratelimit

@ratelimit(key="ip", rate="100/15m", block=True)
def my_view(request):
    ...

# Stricter limit for auth endpoints
@ratelimit(key="ip", rate="5/15m", block=True)
def login_view(request):
    ...
```

For class-based views, use the `@method_decorator` pattern or the `RatelimitMixin`.

## Content Security Policy

Install `django-csp==4.0` and add the middleware. See `csp.md` for policy details.

## Password Validation

Ensure Django's default password validators are active:

```python
AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    {"NAME": "django.contrib.auth.password_validation.MinimumLengthValidator", "OPTIONS": {"min_length": 10}},
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]
```

## Database

```python
# Use environment variables for database credentials
DATABASES = {
    "default": {
        "ENGINE": "django.db.backends.postgresql",
        "NAME": os.environ["DB_NAME"],
        "USER": os.environ["DB_USER"],
        "PASSWORD": os.environ["DB_PASSWORD"],
        "HOST": os.environ["DB_HOST"],
        "PORT": os.environ.get("DB_PORT", "5432"),
        "OPTIONS": {
            "sslmode": "require",  # Enforce TLS for DB connections
        },
    }
}
```

## Logging Suspicious Activity

```python
LOGGING = {
    "version": 1,
    "handlers": {
        "security": {
            "class": "logging.FileHandler",
            "filename": "/var/log/haikus/security.log",
        },
    },
    "loggers": {
        "django.security": {
            "handlers": ["security"],
            "level": "WARNING",
            "propagate": True,
        },
    },
}
```

## Pre-Deployment Checklist

- [ ] `DEBUG = False`
- [ ] `SECRET_KEY` loaded from environment
- [ ] `ALLOWED_HOSTS` set to production domain(s)
- [ ] `SECURE_SSL_REDIRECT = True`
- [ ] HSTS configured with at least 1 year duration
- [ ] Session and CSRF cookies set to `Secure` and `HttpOnly`
- [ ] `X_FRAME_OPTIONS = "DENY"`
- [ ] Database credentials loaded from environment
- [ ] `python manage.py check --deploy` passes with no warnings
- [ ] Rate limiting applied to auth and sensitive endpoints
- [ ] Password validators configured with minimum length >= 10
