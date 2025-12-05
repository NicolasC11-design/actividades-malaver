from django.urls import path
from .views import EntregaListCreateView, EntregaDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', EntregaListCreateView.as_view(), name="entrega-list-create"),
path('<int:pk>/', EntregaDetailView.as_view(), name="entrega-detail"),
] 