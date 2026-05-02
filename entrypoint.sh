#!/bin/bash
set -e

# Skip migrations and static files for bash and empty commands
if [ "$1" != "bash" ] && [ "$1" != "" ] && [ "$1" != "shell" ]; then
    echo "Waiting for database to be ready..."
    # Wait for database to be available
    until python manage.py check --database default; do
        echo "Database is unavailable - sleeping"
        sleep 1
    done
    
    echo "Running migrations..."
    python manage.py migrate --noinput
    
    echo "Collecting static files..."
    python manage.py collectstatic --noinput
    
    echo "Setup complete!"
fi

# If the first argument is a Django management command, prepend 'python manage.py'
if [ "$1" = "runserver" ] || [ "$1" = "migrate" ] || [ "$1" = "collectstatic" ] || [ "$1" = "shell" ] || [ "$1" = "createsuperuser" ]; then
    exec python manage.py "$@"
else
    exec "$@"
fi
