#!/bin/bash
set -e

# Remove a potentially pre-existing server.pid for Rails.
rm -f /app/tmp/pids/server.pid

# Install dependencies
bundle install

# Wait for database
echo "Waiting for database..."
until PGPASSWORD=$DATABASE_PASSWORD psql -h "$DATABASE_HOST" -U "$DATABASE_USER" -c '\q' 2>/dev/null; do
  echo "Database is unavailable - sleeping"
  sleep 1
done

echo "Database is up - executing command"

# Create database if it doesn't exist
bundle exec rake db:create 2>/dev/null || true

# Run migrations
bundle exec rake db:migrate

# Seed database if empty
if [ "$RAILS_ENV" = "development" ]; then
  bundle exec rake db:seed
fi

# Start the server
exec bundle exec puma -C config/puma.rb