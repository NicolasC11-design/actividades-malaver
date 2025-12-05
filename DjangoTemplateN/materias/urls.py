from django.urls import path
from .views import MateriaListCreateView, MateriaDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', MateriaListCreateView.as_view(), name="materias-list-create"),
path('<int:pk>/', MateriaDetailView.as_view(), name="materias-detail"),
] 