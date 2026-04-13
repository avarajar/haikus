from django.contrib import admin

from .models import Item


@admin.register(Item)
class ItemAdmin(admin.ModelAdmin):
    list_display = ["id", "title", "completed", "created_at"]
    list_filter = ["completed"]
    search_fields = ["title", "description"]
