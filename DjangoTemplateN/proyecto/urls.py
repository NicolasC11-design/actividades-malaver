from django.contrib import admin
from django.urls import path, include


urlpatterns = [
path('admin/', admin.site.urls),


path('api/estudiantes/', include('estudiantes.urls')),
path('api/instructores/', include('instructores.urls')),
path('api/cursos/', include('cursos.urls')),
path('api/materias/', include('materias.urls')),
path('api/lecciones/', include('lecciones.urls')),
path('api/tareas/', include('tareas.urls')),
path('api/entregas/', include('entregas.urls')),
path('api/examenes/', include('examenes.urls')),
path('api/calificaciones/', include('calificaciones.urls')),
path('api/asistencia/', include('asistencia.urls')),
]