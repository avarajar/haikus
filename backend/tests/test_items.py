"""Tests for the Item CRUD API."""
import pytest
from rest_framework.test import APIClient

from apps.items.models import Item


@pytest.fixture
def api_client():
    return APIClient()


@pytest.fixture
def sample_item(db):
    return Item.objects.create(title="Test item", description="A test", completed=False)


@pytest.mark.django_db
class TestItemList:
    def test_list_empty(self, api_client):
        response = api_client.get("/api/items/")
        assert response.status_code == 200
        assert response.data["results"] == []

    def test_list_returns_items(self, api_client, sample_item):
        response = api_client.get("/api/items/")
        assert response.status_code == 200
        assert len(response.data["results"]) == 1
        assert response.data["results"][0]["title"] == "Test item"


@pytest.mark.django_db
class TestItemCreate:
    def test_create_valid(self, api_client):
        payload = {"title": "New item", "description": "desc", "completed": False}
        response = api_client.post("/api/items/", payload, format="json")
        assert response.status_code == 201
        assert response.data["title"] == "New item"
        assert Item.objects.count() == 1

    def test_create_missing_title(self, api_client):
        response = api_client.post("/api/items/", {"description": "no title"}, format="json")
        assert response.status_code == 400

    def test_create_blank_title(self, api_client):
        response = api_client.post("/api/items/", {"title": "   "}, format="json")
        assert response.status_code == 400


@pytest.mark.django_db
class TestItemDetail:
    def test_retrieve(self, api_client, sample_item):
        response = api_client.get(f"/api/items/{sample_item.id}/")
        assert response.status_code == 200
        assert response.data["title"] == "Test item"

    def test_retrieve_not_found(self, api_client):
        response = api_client.get("/api/items/99999/")
        assert response.status_code == 404


@pytest.mark.django_db
class TestItemUpdate:
    def test_update(self, api_client, sample_item):
        response = api_client.put(
            f"/api/items/{sample_item.id}/",
            {"title": "Updated", "description": "new desc", "completed": True},
            format="json",
        )
        assert response.status_code == 200
        assert response.data["title"] == "Updated"
        assert response.data["completed"] is True

    def test_partial_update(self, api_client, sample_item):
        response = api_client.patch(f"/api/items/{sample_item.id}/", {"completed": True}, format="json")
        assert response.status_code == 200
        assert response.data["completed"] is True


@pytest.mark.django_db
class TestItemDelete:
    def test_delete(self, api_client, sample_item):
        response = api_client.delete(f"/api/items/{sample_item.id}/")
        assert response.status_code == 204
        assert Item.objects.count() == 0
