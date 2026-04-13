-- =============================================================================
-- Haikus Database Initialization
-- PostgreSQL 17.0
--
-- Usage:
--   psql -U postgres -f init.sql
--
-- This script is idempotent — safe to run multiple times.
-- =============================================================================

-- Create the application user (skip if exists)
DO $$
BEGIN
    IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = 'haikus') THEN
        CREATE ROLE haikus WITH LOGIN PASSWORD 'haikus';
    END IF;
END
$$;

-- Create the database (must run outside a transaction in psql)
SELECT 'CREATE DATABASE haikus OWNER haikus'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'haikus')\gexec

-- Connect to the haikus database and set up extensions
\connect haikus

-- Grant schema privileges to the application user
GRANT ALL PRIVILEGES ON DATABASE haikus TO haikus;
GRANT ALL PRIVILEGES ON SCHEMA public TO haikus;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO haikus;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO haikus;

-- Extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS "pg_trgm";  -- trigram index support for text search
