from django.db import models

from core.base_models import BaseModel


class EmergencyPool(BaseModel):

    current_balance = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        default=0
    )

    total_donations = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        default=0
    )

    total_released = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        default=0
    )

    max_capacity = models.DecimalField(
        max_digits=15,
        decimal_places=2,
        default=2000000
    )

    def fill_percentage(self):

        return (
            self.current_balance /
            self.max_capacity
        ) * 100