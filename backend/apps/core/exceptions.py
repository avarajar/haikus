"""Custom exception handler for DRF that returns consistent error responses."""
import logging

from rest_framework.views import exception_handler

logger = logging.getLogger(__name__)


def custom_exception_handler(exc, context):
    """Wrap DRF exceptions in a consistent {\"error\": ...} envelope."""
    response = exception_handler(exc, context)

    if response is None:
        logger.exception("Unhandled exception in %s", context.get("view"))
        return response

    errors = response.data
    response.data = {
        "error": {
            "status": response.status_code,
            "detail": errors,
        }
    }
    return response
