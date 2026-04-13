from django.contrib import admin
from django.urls import include, path

urlpatterns = [
    path("admin/", admin.site.urls),
    path("health", include("apps.core.urls")),
    path("api/items/", include("apps.items.urls")),
]
