from rest_framework.views import (
    APIView
)

from rest_framework.response import (
    Response
)

from rest_framework.permissions import (
    IsAuthenticated
)

from .models import (
    EmergencyPool
)

from blockchain.services import BlockchainService

class PoolStatusView(
    APIView
):

    permission_classes = [
        IsAuthenticated
    ]

    def get(
        self,
        request
    ):

        pool = EmergencyPool.objects.first()
        if not pool:
            pool = EmergencyPool.objects.create(
                current_balance=0,
                total_donations=0,
                total_released=0,
                max_capacity=2000000,
            )
        
        # Optionally override with live blockchain balance for maximum precision
        try:
            bc_service = BlockchainService()
            if bc_service.is_connected():
                blockchain_balance = bc_service.get_blockchain_total_balance()
                if blockchain_balance > 0:
                    pool.current_balance = blockchain_balance
                    # We don't save here to avoid database churn on every GET, 
                    # but we return the precise live value.
        except Exception:
            pass

        return Response({

            "current_balance":
                pool.current_balance,

            "total_donations":
                pool.total_donations,

            "total_released":
                pool.total_released,

            "max_capacity":
                pool.max_capacity,

            "fill_percentage":

                round(
                    pool.fill_percentage(),
                    2
                )
        })
