from django.urls import path
from rest_framework_simplejwt.views import TokenRefreshView
# pyrefly: ignore [missing-import]
from .views import RegisterView, LoginView, ProfileView

urlpatterns = [
    path('register/', RegisterView.as_view(), name='pikachu-register'),
    path('login/', LoginView.as_view(), name='pikachu-login'),
    path('token/refresh/', TokenRefreshView.as_view(), name='pikachu-token-refresh'),
    path('profile/', ProfileView.as_view(), name='pikachu-profile'),
]
