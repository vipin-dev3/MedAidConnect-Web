from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated, AllowAny
from .services import BlockchainService

class BlockchainLogsView(APIView):
    permission_classes = [AllowAny]

    def get(self, request):
        service = BlockchainService()
        logs = service.get_blockchain_logs()
        return Response(logs)

class BlockchainPoolGrowthView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        service = BlockchainService()
        time_range = request.query_params.get("range", "Week")
        data = service.get_pool_growth_data(time_range=time_range)
        return Response(data)
