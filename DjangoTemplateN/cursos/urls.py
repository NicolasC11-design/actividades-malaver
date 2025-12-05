from django.urls import path
from .views import CursoListCreateView, CursoDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', CursoListCreateView.as_view(), name="Curso-list-create"),
path('<int:pk>/', CursoDetailView.as_view(), name="Curso-detail"),
]