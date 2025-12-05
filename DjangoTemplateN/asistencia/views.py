from rest_framework import generics
from .models import Asistencia
from .serializer import AsistenciaSerializer
from django.shortcuts import render

def home(request):
    asistencia = Asistencia.objects.all()
    return render(request, "asistencia/index.html", {"asistencia": asistencia})

class AsistenciaListCreateView(generics.ListCreateAPIView):
    queryset = Asistencia.objects.all()
    serializer_class = AsistenciaSerializer


class AsistenciaDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Asistencia.objects.all()
    serializer_class = AsistenciaSerializer