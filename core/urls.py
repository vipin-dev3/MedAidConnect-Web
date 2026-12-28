from django.contrib import admin
from django.conf import settings
from django.conf.urls.static import static
from django.urls import (
    path,
    include
)

from drf_spectacular.views import (
    SpectacularAPIView,
    SpectacularSwaggerView
)
from core.views import api_root_view

urlpatterns = [

    path(
        '',
        api_root_view,
        name='api-root'
    ),

    path(
        'admin/',
        admin.site.urls
    ),

    path(
        'api/',
        include('accounts.urls')
    ),

    path(
        'api/',
        include('hospitals.urls')
    ),

    path(
        'api/',
        include('emergency.urls')
    ),

    path(
        'api/',
        include('donations.urls')
    ),

    path(
        'api/',
        include('pool.urls')
    ),

    path(
         'api/',
     include('documents.urls')
    ),

    path(
          'api/',
      include('ocr.urls')
    ),

    path(
        'api/',
        include('blockchain.urls')
    ),

    path(
        'api/',
        include('funds.urls')
    ),

    path(
        'api/',
        include('notifications.urls')
    ),

    path(
        'api/',
        include('feedback.urls')
    ),

    path(
        'api/',
        include('chatbot.urls')
    ),

    path(
        'api/schema/',
        SpectacularAPIView.as_view(),
        name='schema'
    ),

    path(
        'api/docs/',
        SpectacularSwaggerView.as_view(
            url_name='schema'
        ),
        name='swagger-ui'
    ),

    path(
        'api/schema/swagger-ui/',
        SpectacularSwaggerView.as_view(
            url_name='schema'
        ),
        name='swagger-ui-alias'
    ),
]

if settings.DEBUG:

    urlpatterns += static(
        settings.MEDIA_URL,
        document_root=settings.MEDIA_ROOT
    )
