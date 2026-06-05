#!/bin/sh

# ─────────────────────────────────────────────────────────────────
# entrypoint.sh
# This script runs every time the Django container starts.
# It ensures the database is ready before running any commands.
# ─────────────────────────────────────────────────────────────────

set -e  # Exit immediately if any command fails

echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  🚀 Pokemon Django API — Starting up..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# ─────────────────────────────────────────────────────────────────
# Wait for PostgreSQL to be ready
# Docker starts containers in parallel — the DB might not be ready
# when Django tries to connect. We retry every 2 seconds.
# ─────────────────────────────────────────────────────────────────
echo "⏳ Waiting for PostgreSQL to be ready..."

while ! python -c "
import os, psycopg2
try:
    psycopg2.connect(
        dbname=os.environ.get('DB_NAME', 'pokemon_db'),
        user=os.environ.get('DB_USER', 'postgres'),
        password=os.environ.get('DB_PASSWORD', 'postgres'),
        host=os.environ.get('DB_HOST', 'db'),
        port=os.environ.get('DB_PORT', '5432'),
    )
    print('✅ PostgreSQL is ready!')
except psycopg2.OperationalError:
    exit(1)
" 2>/dev/null; do
    echo "   PostgreSQL not ready yet — retrying in 2s..."
    sleep 2
done

# ─────────────────────────────────────────────────────────────────
# Run database migrations
# Creates/updates all database tables based on Django models
# ─────────────────────────────────────────────────────────────────
echo ""
echo "📦 Running database migrations..."
python manage.py makemigrations --no-input
python manage.py migrate --no-input

# ─────────────────────────────────────────────────────────────────
# Collect static files (for production use with a web server)
# ─────────────────────────────────────────────────────────────────
echo ""
echo "📁 Collecting static files..."
python manage.py collectstatic --no-input --clear 2>/dev/null || echo "   (static files skipped)"

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✅ Setup complete! Starting Django server on port 8000..."
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# ─────────────────────────────────────────────────────────────────
# Start Django development server
# 0.0.0.0 makes it accessible from outside the container
# ─────────────────────────────────────────────────────────────────
exec python manage.py runserver 0.0.0.0:8000
