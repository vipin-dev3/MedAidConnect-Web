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

        pool, created = (
            EmergencyPool.objects.get_or_create(

                id=1,

                defaults={

                    "current_balance": 0,

                    "total_donations": 0,

                    "total_released": 0,

                    "max_capacity": 2000000
                }
            )
        )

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