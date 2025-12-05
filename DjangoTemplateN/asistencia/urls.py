from django.urls import path
from .views import AsistenciaListCreateView, AsistenciaDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', AsistenciaListCreateView.as_view(), name="asistencia-list-create"),
path('<int:pk>/', AsistenciaDetailView.as_view(), name="asistencia-detail"),
] 