from django.db import models
from core.base_models import BaseModel
from emergency.models import EmergencyRequest
from hospitals.models import Hospital
from accounts.models import User

class EmergencyPool(BaseModel):
    current_balance = models.DecimalField(max_digits=15, decimal_places=2, default=0)
    total_received = models.DecimalField(max_digits=15, decimal_places=2, default=0)
    total_disbursed = models.DecimalField(max_digits=15, decimal_places=2, default=0)
    max_capacity = models.DecimalField(max_digits=15, decimal_places=2, default=2000000)

    def fill_percentage(self):
        if not self.max_capacity:
            return 0
        return (self.current_balance / self.max_capacity) * 100

class PoolAllocation(BaseModel):
    emergency = models.ForeignKey(EmergencyRequest, on_delete=models.CASCADE, related_name="pool_allocations")
    hospital = models.ForeignKey(Hospital, on_delete=models.CASCADE, related_name="pool_allocations")
    approved_by = models.ForeignKey(User, on_delete=models.SET_NULL, null=True, related_name="pool_allocations")
    amount = models.DecimalField(max_digits=12, decimal_places=2)
    status = models.CharField(max_length=30, default="SUCCESS")
    blockchain_hash = models.CharField(max_length=255, blank=True, null=True)
