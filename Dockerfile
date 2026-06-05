# ─────────────────────────────────────────────────────────────────
# Stage 1: Base image
# Using Python 3.12 slim for a smaller, production-friendly image
# ─────────────────────────────────────────────────────────────────
FROM python:3.12-slim

# ─────────────────────────────────────────────────────────────────
# Set environment variables
# PYTHONDONTWRITEBYTECODE : Prevents Python from writing .pyc files
# PYTHONUNBUFFERED        : Ensures logs appear in real-time (no buffering)
# ─────────────────────────────────────────────────────────────────
ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

# ─────────────────────────────────────────────────────────────────
# Set working directory inside the container
# All subsequent commands will run from /app
# ─────────────────────────────────────────────────────────────────
WORKDIR /app

# ─────────────────────────────────────────────────────────────────
# Install system dependencies
# libpq-dev  : Required to build psycopg2 (PostgreSQL adapter)
# gcc        : C compiler needed for some Python packages
# --no-install-recommends : Keeps image size minimal
# ─────────────────────────────────────────────────────────────────
RUN apt-get update && apt-get install -y --no-install-recommends \
    libpq-dev \
    gcc \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# ─────────────────────────────────────────────────────────────────
# Copy requirements first (Docker layer caching optimization)
# This way, pip install only re-runs when requirements.txt changes
# ─────────────────────────────────────────────────────────────────
COPY requirements.txt .

# ─────────────────────────────────────────────────────────────────
# Install Python dependencies
# --no-cache-dir : Reduces image size by not storing pip cache
# ─────────────────────────────────────────────────────────────────
RUN pip install --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ─────────────────────────────────────────────────────────────────
# Copy the entire Django project into the container
# ─────────────────────────────────────────────────────────────────
COPY . .

# ─────────────────────────────────────────────────────────────────
# Copy and set permissions on the entrypoint script
# This script handles migrations + starting the server
# ─────────────────────────────────────────────────────────────────
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# ─────────────────────────────────────────────────────────────────
# Expose port 8000 (Django's default development/production port)
# ─────────────────────────────────────────────────────────────────
EXPOSE 8000

# ─────────────────────────────────────────────────────────────────
# Run the entrypoint script when the container starts
# It will: wait for DB → run migrations → start Django server
# ─────────────────────────────────────────────────────────────────
ENTRYPOINT ["/entrypoint.sh"]
