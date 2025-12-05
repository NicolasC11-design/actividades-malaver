from django.db import models

class Instructor(models.Model):
    nombre = models.CharField(max_length=150)
    email = models.EmailField(unique=True)

def __str__(self):
    return self.nombre