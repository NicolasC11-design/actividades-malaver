from django.urls import path
from .views import LeccionListCreateView, LeccionDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', LeccionListCreateView.as_view(), name="lecciones-list-create"),
path('<int:pk>/', LeccionDetailView.as_view(), name="lecciones-detail"),
] 