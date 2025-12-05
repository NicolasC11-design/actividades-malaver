from rest_framework import generics
from .models import Instructor
from .serializer import InstructorSerializer
from django.shortcuts import render

def home(request):
    instructores = Instructor.objects.all()
    return render(request, "instructores/index.html", {"instructores": instructores})

class InstructorListCreateView(generics.ListCreateAPIView):
    queryset = Instructor.objects.all()
    serializer_class = InstructorSerializer


class InstructorDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Instructor.objects.all() 
    serializer_class = InstructorSerializer