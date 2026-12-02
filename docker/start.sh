#!/usr/bin/env bash
set -e

PORT="${PORT:-8080}"

# Configure Apache to listen on Render's dynamic $PORT
sed -i "s/Listen 80/Listen ${PORT}/g" /etc/apache2/ports.conf
sed -i "s/:80>/:${PORT}>/g" /etc/apache2/sites-available/000-default.conf

# Ensure storage symlink and clean caches
php artisan storage:link || true
php artisan config:clear || true
php artisan view:cache || true

# Run pending migrations safely if DB is configured
php artisan migrate --force || echo "Warning: migrate skipped or failed; check DB env vars."

exec apache2-foreground
