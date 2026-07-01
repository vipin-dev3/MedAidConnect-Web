from django.apps import AppConfig


class EmergencyConfig(AppConfig):
    name = 'emergency'

    def ready(self):
        import emergency.signals
