from rest_framework import generics
from .models import Calificacion
from .serializer import CalificacionSerializer
from django.shortcuts import render

def home(request):
    calificaciones = Calificacion.objects.all()
    return render(request, "calificaciones/index.html", {"calificaciones": calificaciones})

class CalificacionListCreateView(generics.ListCreateAPIView):
    queryset = Calificacion.objects.all()
    serializer_class = CalificacionSerializer


class CalificacionDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Calificacion.objects.all()
    serializer_class = CalificacionSerializer