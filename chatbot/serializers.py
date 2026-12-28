from rest_framework import serializers


class ChatbotHistoryTurnSerializer(serializers.Serializer):
    role = serializers.ChoiceField(choices=["user", "assistant"])
    content = serializers.CharField(max_length=1000, trim_whitespace=True)


class ChatbotQuerySerializer(serializers.Serializer):
    message = serializers.CharField(min_length=1, max_length=1000, trim_whitespace=True)
    history = ChatbotHistoryTurnSerializer(many=True, required=False, default=list)

    def validate_history(self, value):
        # Keep only the most recent 10 turns to bound prompt size
        return value[-10:]
