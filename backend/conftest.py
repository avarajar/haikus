"""Root conftest for pytest-django. Provides reusable fixtures for the test suite."""

import pytest
from rest_framework.test import APIClient


@pytest.fixture()
def api_client() -> APIClient:
    """Return a DRF APIClient instance."""
    return APIClient()


@pytest.fixture()
def item_payload() -> dict:
    """Return a valid payload for creating an Item."""
    return {
        "title": "Test item",
        "description": "A test description",
        "completed": False,
    }


@pytest.fixture()
def create_item(api_client, item_payload):
    """Factory fixture: create an Item via the API and return the response data."""

    def _create(overrides: dict | None = None) -> dict:
        payload = {**item_payload, **(overrides or {})}
        response = api_client.post("/api/items/", payload, format="json")
        assert response.status_code == 201, response.data
        return response.data

    return _create
