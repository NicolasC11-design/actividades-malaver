from django.urls import path
from .views import TareaListCreateView, TareaDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', TareaListCreateView.as_view(), name="tareas-list-create"),
path('<int:pk>/', TareaDetailView.as_view(), name="tareas-detail"),
] 