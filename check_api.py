import os
import django
from rest_framework.test import APIRequestFactory, force_authenticate
from emergency.views import EmergencyRequestViewSet
from accounts.models import User

os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'core.settings')
django.setup()

def check_list_for_reviewer():
    factory = APIRequestFactory()
    user = User.objects.get(username='reviewadmin')
    view = EmergencyRequestViewSet.as_view({'get': 'list'})
    
    # Check with status=UNDER_REVIEW
    request = factory.get('/api/emergencies/', {'status': 'UNDER_REVIEW'})
    force_authenticate(request, user=user)
    response = view(request)
    
    print(f"User: {user.username}, Role: {user.role}")
    print(f"Status Code: {response.status_code}")
    print(f"Results Count: {len(response.data)}")
    if response.data:
        print(f"First Result: {response.data[0]['patient_name']} (Status: {response.data[0]['status']})")

if __name__ == "__main__":
    check_list_for_reviewer()
