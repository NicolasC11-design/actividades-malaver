from django.urls import path
from .views import ExamenListCreateView, ExamenDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', ExamenListCreateView.as_view(), name="examenes-list-create"),
path('<int:pk>/', ExamenDetailView.as_view(), name="examenes-detail"),
] 