from django.db import connection
from django.core.cache import cache
from rest_framework.decorators import api_view
from rest_framework.response import Response


@api_view(["GET"])
def health_check(request):
    """Return service health including database and cache connectivity."""
    status = {"status": "ok", "database": "ok", "cache": "ok"}
    http_status = 200

    # Check database
    try:
        with connection.cursor() as cursor:
            cursor.execute("SELECT 1")
    except Exception:
        status["database"] = "unavailable"
        status["status"] = "degraded"
        http_status = 503

    # Check Redis cache
    try:
        cache.set("_health", "1", timeout=5)
        cache.get("_health")
    except Exception:
        status["cache"] = "unavailable"
        status["status"] = "degraded"
        http_status = 503

    return Response(status, status=http_status)
