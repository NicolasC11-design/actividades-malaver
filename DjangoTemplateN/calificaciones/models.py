from django.db import models


class Calificacion(models.Model):
    puntaje = models.IntegerField()


def __str__(self):
    return str(self.puntaje)