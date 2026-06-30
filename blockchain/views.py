from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .services import BlockchainService

class BlockchainLogsView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        service = BlockchainService()
        logs = service.get_blockchain_logs()
        return Response(logs)
