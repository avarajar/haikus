#!/usr/bin/env python3
"""
Seed script for the Items table.

Inserts sample Item records directly via psycopg (no Django ORM dependency).
The backend agent owns the Django model and migrations; this script operates
at the SQL level so it can run independently.

Requires: psycopg==3.3.3

Usage:
    DATABASE_URL=postgresql+psycopg://haikus:haikus@localhost:5432/haikus \
        python seed_items.py

The script is idempotent — it skips inserts when rows with matching titles
already exist.
"""

import os
import sys

try:
    import psycopg
except ImportError:
    print("ERROR: psycopg is not installed. Run: pip install 'psycopg==3.3.3'")
    sys.exit(1)


DATABASE_URL = os.environ.get(
    "DATABASE_URL",
    "postgresql://haikus:haikus@localhost:5432/haikus",
)

# Strip the "+psycopg" driver hint if present — psycopg uses plain postgresql://
conninfo = DATABASE_URL.replace("postgresql+psycopg://", "postgresql://")

SEED_ITEMS = [
    {
        "title": "Buy groceries",
        "description": "Milk, eggs, bread, and fresh vegetables from the farmers market",
        "completed": False,
    },
    {
        "title": "Write project README",
        "description": "Document setup steps, environment variables, and architecture decisions",
        "completed": True,
    },
    {
        "title": "Schedule dentist appointment",
        "description": None,
        "completed": False,
    },
    {
        "title": "Review pull request #42",
        "description": "Check the new caching layer for edge cases",
        "completed": False,
    },
    {
        "title": "Update dependencies",
        "description": "Run pip-compile and verify test suite still passes",
        "completed": True,
    },
    {
        "title": "Fix login redirect bug",
        "description": "Users are sent to /dashboard instead of their saved return URL",
        "completed": False,
    },
    {
        "title": "Prepare sprint demo",
        "description": "Slides covering the new search feature and performance improvements",
        "completed": False,
    },
    {
        "title": "Clean up Docker volumes",
        "description": None,
        "completed": True,
    },
    {
        "title": "Add pagination to item list",
        "description": "Backend already supports limit/offset; wire it to the frontend",
        "completed": False,
    },
    {
        "title": "Set up CI pipeline",
        "description": "GitHub Actions workflow with lint, test, and build stages",
        "completed": False,
    },
    {
        "title": "Backup production database",
        "description": "Run pg_dump and upload to S3 before the migration",
        "completed": True,
    },
    {
        "title": "Research caching strategies",
        "description": "Compare Redis TTL patterns: cache-aside vs write-through for our read-heavy workload",
        "completed": False,
    },
]


def seed():
    with psycopg.connect(conninfo) as conn:
        with conn.cursor() as cur:
            # Check that the items table exists
            cur.execute(
                """
                SELECT EXISTS (
                    SELECT FROM information_schema.tables
                    WHERE table_schema = 'public'
                      AND table_name = 'items_item'
                );
                """
            )
            (table_exists,) = cur.fetchone()

            if not table_exists:
                # Fall back to the simpler table name (depends on Django app label)
                cur.execute(
                    """
                    SELECT EXISTS (
                        SELECT FROM information_schema.tables
                        WHERE table_schema = 'public'
                          AND table_name = 'item'
                    );
                    """
                )
                (table_exists,) = cur.fetchone()
                table_name = "item"
            else:
                table_name = "items_item"

            if not table_exists:
                print(
                    "ERROR: Neither 'items_item' nor 'item' table found. "
                    "Run Django migrations first: python manage.py migrate"
                )
                sys.exit(1)

            inserted = 0
            skipped = 0

            for item in SEED_ITEMS:
                cur.execute(
                    f"SELECT 1 FROM {table_name} WHERE title = %s LIMIT 1",
                    (item["title"],),
                )
                if cur.fetchone():
                    skipped += 1
                    continue

                cur.execute(
                    f"""
                    INSERT INTO {table_name} (title, description, completed)
                    VALUES (%s, %s, %s)
                    """,
                    (item["title"], item["description"], item["completed"]),
                )
                inserted += 1

        conn.commit()

    print(f"Seed complete: {inserted} inserted, {skipped} skipped (already exist).")


if __name__ == "__main__":
    seed()
