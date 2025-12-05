from django.db import models


class Examen(models.Model):
    titulo = models.CharField(max_length=150)


def __str__(self):
    return self.titulo