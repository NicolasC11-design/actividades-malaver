from rest_framework import generics
from .models import Tarea
from .serializer import TareaSerializer
from django.shortcuts import render

def home(request):
    tareas = Tarea.objects.all()
    return render(request, "tareas/index.html", {"tareas": tareas}) 

class TareaListCreateView(generics.ListCreateAPIView):
    queryset = Tarea.objects.all()
    serializer_class = TareaSerializer


class TareaDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Tarea.objects.all()
    serializer_class = TareaSerializer