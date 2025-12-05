from rest_framework import generics
from .models import Entrega
from .serializer import EntregaSerializer
from django.shortcuts import render

def home(request):
    entregas = Entrega.objects.all()
    return render(request, "entregas/index.html", {"entregas": entregas})

class EntregaListCreateView(generics.ListCreateAPIView):
    queryset = Entrega.objects.all()
    serializer_class = EntregaSerializer


class EntregaDetailView(generics.RetrieveUpdateDestroyAPIView):
    queryset = Entrega.objects.all()
    serializer_class = EntregaSerializer 