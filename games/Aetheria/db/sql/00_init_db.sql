-- AETHERIA · 00 · Database, roles, search_path
-- Run as a Postgres superuser ONCE per environment.
-- All later scripts (01_*..16_*) connect as `aetheria_migrator` to db `aetheria`.

\echo '== creating roles =='
DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'aetheria_app') THEN
    CREATE ROLE aetheria_app LOGIN PASSWORD 'CHANGE_ME_app';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'aetheria_readonly') THEN
    CREATE ROLE aetheria_readonly LOGIN PASSWORD 'CHANGE_ME_ro';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'aetheria_migrator') THEN
    CREATE ROLE aetheria_migrator LOGIN PASSWORD 'CHANGE_ME_mig' CREATEDB;
  END IF;
END$$;

\echo '== creating database =='
SELECT 'CREATE DATABASE aetheria OWNER aetheria_migrator ENCODING ''UTF8'' LC_COLLATE ''C'' LC_CTYPE ''C'' TEMPLATE template0'
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'aetheria')
\gexec

\connect aetheria

\echo '== granting =='
GRANT CONNECT ON DATABASE aetheria TO aetheria_app, aetheria_readonly;
GRANT USAGE ON SCHEMA public TO aetheria_app, aetheria_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO aetheria_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT ON TABLES TO aetheria_readonly;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES TO aetheria_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public
  GRANT SELECT ON SEQUENCES TO aetheria_readonly;
