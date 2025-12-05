from rest_framework import generics
from .models import Curso
from .serializer import CursoSerializer
from django.shortcuts import render

def home(request):
    cursos = Curso.objects.all()
    return render(request, "cursos/index.html", {"cursos": cursos})

class CursoListCreateView(generics.ListCreateAPIView):
    queryset = Curso.objects.all() 
    serializer_class = CursoSerializer


class CursoDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Curso.objects.all()
    serializer_class = CursoSerializer