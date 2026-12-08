#!/bin/sh
set -e

# Run an initial setup script for the PostgreSQL database
if [ -f .devcontainer/setup-postgresql.sql ]; then
  echo "Waiting for PostgreSQL to be ready..."
  until pg_isready -h 127.0.0.1 -U postgres -d postgres >/dev/null 2>&1; do
    sleep 1
  done

  # Only load the seed data if the main table is missing (avoids errors on rebuilds).
  if [ "$(PGPASSWORD=postgres psql -h 127.0.0.1 -U postgres -d postgres -tAc "SELECT to_regclass('public.staff');")" = "" ]; then
    echo "Loading initial database schema/data..."
    PGPASSWORD=postgres psql -v ON_ERROR_STOP=1 -h 127.0.0.1 -U postgres -d postgres -f .devcontainer/setup-postgresql.sql
    echo "Database setup complete."
  else
    echo "Database already initialized; skipping seed SQL."
  fi
fi