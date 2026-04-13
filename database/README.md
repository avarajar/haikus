# Database — Haikus

PostgreSQL 17.0 as the primary datastore, Redis 7.4.0 for caching.

## Connection URLs

| Service    | URL                                                        |
|------------|------------------------------------------------------------|
| PostgreSQL | `postgresql+psycopg://haikus:haikus@localhost:5432/haikus` |
| Redis      | `redis://localhost:6379/0`                                 |

Django reads `DATABASE_URL` and `REDIS_URL` from the environment (or `.env`).

The `+psycopg` driver hint tells Django/SQLAlchemy to use the `psycopg` (v3) adapter. When connecting with plain `psql` or the seed script, drop the hint:

```
postgresql://haikus:haikus@localhost:5432/haikus
```

## Quick Start

```bash
# 1. Start PostgreSQL and Redis via Docker Compose
docker compose up -d postgres redis

# 2. Initialize the database (create user, database, extensions)
psql -U postgres -f database/init.sql

# 3. Run Django migrations (handled by the backend)
cd backend && python manage.py migrate

# 4. Seed sample data
DATABASE_URL=postgresql://haikus:haikus@localhost:5432/haikus \
    python database/seed/seed_items.py
```

## Connecting with psql

```bash
psql -h localhost -p 5432 -U haikus -d haikus
# Password: haikus
```

## Connecting with Redis CLI

```bash
redis-cli -h localhost -p 6379
# SELECT 0
```

## Backup

```bash
./scripts/db-backup.sh
```

Creates a timestamped compressed dump in `backups/`, e.g. `backups/haikus_20260413_143022.sql.gz`.

Options:

```bash
./scripts/db-backup.sh              # Uses defaults (localhost, haikus user/db)
PGHOST=prod-db PGUSER=admin ./scripts/db-backup.sh   # Override connection
```

## Restore

```bash
./scripts/db-restore.sh backups/haikus_20260413_143022.sql.gz
```

This drops and recreates the target database, then restores from the dump. **Use with caution in production.**

## Key Files

| Path                         | Purpose                              |
|------------------------------|--------------------------------------|
| `database/init.sql`          | DB + user + extension bootstrap      |
| `database/seed/seed_items.py`| Seed script (12 sample items)        |
| `scripts/db-backup.sh`       | pg_dump wrapper with timestamps      |
| `scripts/db-restore.sh`      | pg_restore wrapper                   |

## Extensions

The `init.sql` script enables:

- **uuid-ossp** — UUID generation functions (`uuid_generate_v4()`)
- **pg_trgm** — Trigram-based text similarity indexes for fast `LIKE`/`ILIKE` queries
