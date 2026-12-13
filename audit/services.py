from .models import AuditLog


def create_log(

    actor,

    action,

    entity_type,

    entity_id,

    details=None
):

    AuditLog.objects.create(

        actor=actor,

        action=action,

        entity_type=entity_type,

        entity_id=entity_id,

        details=details or {}
    )
