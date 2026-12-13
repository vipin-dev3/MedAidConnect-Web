"""
Render / Cloud Deployment Entrypoint
Allows cloud hosts defaulting to `gunicorn app:app` or `uvicorn app:app`
to seamlessly serve the Django application.
"""
import os
import django

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'core.settings')
django.setup()

from core.wsgi import application as app  # noqa: E402

# Alias for both `app` and `application`
application = app
