from rest_framework import generics
from .models import Materia
from .serializer import MateriaSerializer
from django.shortcuts import render

def home(request):
    materias = Materia.objects.all()
    return render(request, "materias/index.html", {"materias": materias})

class MateriaListCreateView(generics.ListCreateAPIView):
    queryset = Materia.objects.all()
    serializer_class = MateriaSerializer


class MateriaDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Materia.objects.all()
    serializer_class = MateriaSerializer 