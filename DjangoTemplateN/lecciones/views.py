from rest_framework import generics
from .models import Leccion
from .serializer import LeccionSerializer
from django.shortcuts import render

def home(request):
    lecciones = Leccion.objects.all()
    return render(request, "lecciones/index.html", {"lecciones": lecciones})

class LeccionListCreateView(generics.ListCreateAPIView):
    queryset = Leccion.objects.all()
    serializer_class = LeccionSerializer


class LeccionDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Leccion.objects.all()
    serializer_class = LeccionSerializer 