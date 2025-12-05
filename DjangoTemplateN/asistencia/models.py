from django.db import models
from estudiantes.models import Estudiante
from lecciones.models import Leccion


class Asistencia(models.Model):
    estudiante = models.ForeignKey(Estudiante, on_delete=models.CASCADE)
    leccion = models.ForeignKey(Leccion, on_delete=models.CASCADE)
    presente = models.BooleanField(default=False)
    fecha = models.DateField(auto_now_add=True)

def __str__(self):
    return f"{self.estudiante} - {self.leccion}"