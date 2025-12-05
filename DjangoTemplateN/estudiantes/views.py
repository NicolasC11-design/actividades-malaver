from rest_framework import generics
from .models import Estudiante
from .serializer import EstudianteSerializer
from django.shortcuts import render

def home(request):
    estudiantes = Estudiante.objects.all()
    return render(request, "estudiantes/index.html", {"estudiantes": estudiantes})

class EstudianteListCreateView(generics.ListCreateAPIView):
    queryset = Estudiante.objects.all()
    serializer_class = EstudianteSerializer


class EstudianteDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Estudiante.objects.all() 
    serializer_class = EstudianteSerializer