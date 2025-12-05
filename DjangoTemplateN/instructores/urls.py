from django.urls import path
from .views import InstructorListCreateView, InstructorDetailView
from .views import home

urlpatterns = [
path('index', home, name="home"),
path('', InstructorListCreateView.as_view(), name="instructores-list-create"),
path('<int:pk>/', InstructorDetailView.as_view(), name="instructores-detail"),
]