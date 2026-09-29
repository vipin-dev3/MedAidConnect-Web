import logging
from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
try:
    from google.oauth2 import id_token
    from google.auth.transport import requests as google_requests
    GOOGLE_AUTH_AVAILABLE = True
except (ImportError, Exception) as import_err:
    id_token = None
    google_requests = None
    GOOGLE_AUTH_AVAILABLE = False
    logger.warning(f"Google auth libraries unavailable: {import_err}")
from django.contrib.auth import get_user_model
from rest_framework_simplejwt.tokens import RefreshToken
from decouple import config

logger = logging.getLogger(__name__)
User = get_user_model()

ALLOWED_CLIENT_IDS = {
    config('GOOGLE_CLIENT_ID', default='177047582793-shkptrpqh1jde9amdiljr7adp937h32r.apps.googleusercontent.com'),
    '177047582793-shkptrpqh1jde9amdiljr7adp937h32r.apps.googleusercontent.com',
    '177047582793-q764dutul5k6ls2u00ussndvsk4jj3h2.apps.googleusercontent.com',
}

class GoogleLoginView(APIView):
    def post(self, request):
        if not GOOGLE_AUTH_AVAILABLE or id_token is None or google_requests is None:
            return Response(
                {'error': 'Google authentication is currently unavailable on this server.'},
                status=status.HTTP_503_SERVICE_UNAVAILABLE
            )

        token = request.data.get('token')
        if not token:
            return Response({'error': 'Token is required'}, status=status.HTTP_400_BAD_REQUEST)

        try:
            # Verify the ID token signature and issuer with Google
            idinfo = id_token.verify_oauth2_token(token, google_requests.Request(), audience=None)

            # Validate that the audience belongs to one of our registered Google client IDs
            token_aud = idinfo.get('aud')
            if token_aud not in ALLOWED_CLIENT_IDS:
                logger.warning(f"Google login audience mismatch: {token_aud} not in {ALLOWED_CLIENT_IDS}")
                return Response({'error': f'Audience mismatch: {token_aud}'}, status=status.HTTP_400_BAD_REQUEST)

            email = idinfo.get('email')
            if not email:
                return Response({'error': 'Email not provided in Google token'}, status=status.HTTP_400_BAD_REQUEST)

            first_name = idinfo.get('given_name', '')
            last_name = idinfo.get('family_name', '')
            
            # Check if user exists by email
            user = User.objects.filter(email__iexact=email).first()
            
            if user:
                # If user exists but is NOT a donor, reject Google login
                if user.role != User.Role.DONOR:
                    return Response(
                        {'error': 'Google login is only available for Donors. Please use your credentials.'}, 
                        status=status.HTTP_403_FORBIDDEN
                    )
            else:
                # Generate unique username
                base_username = email.split('@')[0]
                username = base_username
                counter = 1
                while User.objects.filter(username=username).exists():
                    username = f"{base_username}_{counter}"
                    counter += 1

                # Create new user as verified Donor
                user = User.objects.create(
                    email=email,
                    username=username,
                    first_name=first_name,
                    last_name=last_name,
                    role=User.Role.DONOR,
                    is_verified=True
                )
                user.set_unusable_password()
                user.save()

            # Generate JWT tokens
            refresh = RefreshToken.for_user(user)
            
            return Response({
                'access': str(refresh.access_token),
                'refresh': str(refresh),
                'user': {
                    'username': user.username,
                    'email': user.email,
                    'role': user.role
                }
            })

        except ValueError as ve:
            logger.warning(f"Invalid Google token received: {ve}")
            return Response({'error': f'Invalid Google token: {str(ve)}'}, status=status.HTTP_400_BAD_REQUEST)
        except Exception as e:
            logger.exception("Unexpected error in GoogleLoginView")
            return Response({'error': str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
