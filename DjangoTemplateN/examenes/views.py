from rest_framework import generics
from .models import Examen
from .serializer import ExamenSerializer
from django.shortcuts import render

def home(request):
    examenes = Examen.objects.all()
    return render(request, " examenes/index.html", {"examenes ":  examenes })

class ExamenListCreateView(generics.ListCreateAPIView):
    queryset = Examen.objects.all()
    serializer_class = ExamenSerializer 


class ExamenDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Examen.objects.all()
    serializer_class = ExamenSerializer 