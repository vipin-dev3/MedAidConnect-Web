#!/usr/bin/env bash
# Exit on error
set -o errexit

# Install python dependencies
pip install -r requirements.txt

# Collect static files with whitenoise
python manage.py collectstatic --no-input

# Run database migrations
python manage.py migrate

# Seed database records and guarantee demo credentials
python manage.py seed_initial_data
