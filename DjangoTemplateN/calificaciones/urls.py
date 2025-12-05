from django.urls import path
from .views import CalificacionListCreateView, CalificacionDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', CalificacionListCreateView.as_view(), name="calificacion-list-create"),
path('<int:pk>/', CalificacionDetailView.as_view(), name="calificacion-detail"),
]