from rest_framework import status
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView

from .serializers import ChatbotQuerySerializer
from .services import answer_chatbot_query


class ChatbotQueryView(APIView):
    """Role-scoped MedAid Assistant endpoint backed by Gemini + live DB fallback."""

    permission_classes = [AllowAny]

    def post(self, request):
        serializer = ChatbotQuerySerializer(data=request.data)
        if not serializer.is_valid():
            return Response(serializer.errors, status=status.HTTP_400_BAD_REQUEST)

        result = answer_chatbot_query(
            user=request.user if request.user and request.user.is_authenticated else None,
            message=serializer.validated_data["message"],
            history=serializer.validated_data.get("history", []),
        )
        return Response(result, status=status.HTTP_200_OK)
