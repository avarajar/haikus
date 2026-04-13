# Content Security Policy (CSP) — React 19 + Vite Frontend

## Recommended Policy

This policy is tuned for a React 19 SPA built with Vite, served from the same origin as the API or behind a reverse proxy.

### Django Backend (via django-csp==4.0)

Add `csp.middleware.CSPMiddleware` to `MIDDLEWARE` and configure in settings:

```python
# CSP configuration for django-csp 4.0
CONTENT_SECURITY_POLICY = {
    "DIRECTIVES": {
        "default-src": ["'self'"],
        "script-src": ["'self'"],
        "style-src": ["'self'", "'unsafe-inline'"],   # Vite injects inline styles
        "img-src": ["'self'", "data:", "blob:"],
        "font-src": ["'self'"],
        "connect-src": ["'self'"],
        "frame-src": ["'none'"],
        "object-src": ["'none'"],
        "base-uri": ["'self'"],
        "form-action": ["'self'"],
        "frame-ancestors": ["'none'"],
        "upgrade-insecure-requests": True,
    },
}

# Use report-only mode first to find violations without breaking the site
CONTENT_SECURITY_POLICY_REPORT_ONLY = {
    "DIRECTIVES": {
        "default-src": ["'self'"],
        "report-uri": ["/csp-report/"],
        # ... same directives as above ...
    },
}
```

### Nginx / Reverse Proxy Alternative

If the frontend is served by nginx rather than Django, set the header in `headers.conf` instead. See `headers.conf` in this directory.

### Meta Tag Alternative (index.html)

For simple deployments, add a meta tag in the frontend `index.html`:

```html
<meta http-equiv="Content-Security-Policy"
      content="default-src 'self'; script-src 'self'; style-src 'self' 'unsafe-inline'; img-src 'self' data: blob:; font-src 'self'; connect-src 'self'; frame-src 'none'; object-src 'none'; base-uri 'self'; form-action 'self'; frame-ancestors 'none'; upgrade-insecure-requests;">
```

## Development Mode

During development, Vite's HMR requires a more permissive policy. Use a separate dev CSP or disable CSP locally:

```python
if DEBUG:
    CONTENT_SECURITY_POLICY = {
        "DIRECTIVES": {
            "default-src": ["'self'"],
            "script-src": ["'self'", "'unsafe-inline'", "'unsafe-eval'"],  # Vite HMR
            "style-src": ["'self'", "'unsafe-inline'"],
            "connect-src": ["'self'", "ws://localhost:*"],  # Vite WebSocket
            "img-src": ["'self'", "data:", "blob:"],
        },
    }
```

## Common Adjustments

| Need | Directive change |
|------|-----------------|
| Google Fonts | Add `https://fonts.googleapis.com` to `style-src`, `https://fonts.gstatic.com` to `font-src` |
| CDN assets | Add CDN origin to `script-src` and `style-src` |
| External API calls | Add API origin to `connect-src` |
| Embedded YouTube/Vimeo | Add origin to `frame-src` |
| Inline scripts (avoid if possible) | Add `'nonce-<random>'` to `script-src` per request |

## Monitoring Violations

Set up a CSP report endpoint or use a service like `report-uri.com`:

```python
# In CONTENT_SECURITY_POLICY["DIRECTIVES"]:
"report-uri": ["/csp-report/"],
```

Create a Django view that logs the JSON report body, or forward to a monitoring service.
