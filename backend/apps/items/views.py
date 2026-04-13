from rest_framework import viewsets

from .models import Item
from .serializers import ItemSerializer


class ItemViewSet(viewsets.ModelViewSet):
    """CRUD viewset for Item.

    GET    /api/items/       — list (paginated)
    POST   /api/items/       — create
    GET    /api/items/{id}/   — retrieve
    PUT    /api/items/{id}/   — update
    PATCH  /api/items/{id}/   — partial update
    DELETE /api/items/{id}/   — destroy
    """

    queryset = Item.objects.all()
    serializer_class = ItemSerializer
