"""Management command to seed the database with sample Item records."""
from django.core.management.base import BaseCommand

from apps.items.models import Item

SAMPLE_ITEMS = [
    {"title": "Buy groceries", "description": "Milk, eggs, bread, and coffee", "completed": False},
    {"title": "Read a book", "description": "Finish the current chapter of Dune", "completed": False},
    {"title": "Write haikus", "description": "Compose three haikus about spring", "completed": True},
    {"title": "Deploy the app", "description": "Push the latest changes to production", "completed": False},
    {"title": "Clean the kitchen", "description": "Dishes, counters, and sweep the floor", "completed": True},
]


class Command(BaseCommand):
    help = "Seed the database with sample Item records."

    def handle(self, *args, **options):
        created = 0
        for data in SAMPLE_ITEMS:
            _, was_created = Item.objects.get_or_create(title=data["title"], defaults=data)
            if was_created:
                created += 1
        self.stdout.write(self.style.SUCCESS(f"Seeded {created} item(s). Total: {Item.objects.count()}."))
