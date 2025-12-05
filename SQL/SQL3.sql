// ===============================================================
//             1. CAMBIAR / CREAR BASES DE DATOS
// ===============================================================

// Cambiar o crear base de datos
use Cursos;

// Ver base actual
db;

// Mostrar todas las bases de datos
show dbs;

// ===============================================================
//             2. CREACIÓN DE COLECCIONES
// ===============================================================

// Crear colección explícitamente
db.createCollection("alumno");
db.createCollection("curso");
db.createCollection("estudiantes");

// Mostrar colecciones
show collections;

// ===============================================================
//             3. INSERTAR UN DOCUMENTO
// ===============================================================

db.alumno.insert({
  nombre: "Juan Pérez",
  edad: 22,
  carrera: "Estadística"
});

// ===============================================================
//             4. INSERTAR MÚLTIPLES DOCUMENTOS
// ===============================================================

db.curso.insert([
  {
    nombre: "Probabilidad II",
    creditos: 10,
    horas: { teoria: 6, practica: 4 },
    temas: ["Probabilidad", "Distribuciones"]
  },
  {
    nombre: "Estadística Inferencial",
    creditos: 8,
    horas: { teoria: 5, practica: 3 },
    temas: ["Muestreo", "Estimación"]
  },
  {
    nombre: "Bases de Datos",
    creditos: 12,
    horas: { teoria: 4, practica: 8 },
    temas: ["SQL", "NoSQL"]
  }
]);

// ===============================================================
//                5. CONSULTAS BÁSICAS
// ===============================================================

// Ver todos los documentos
db.alumno.find();

// Salida bonita
db.alumno.find().pretty();

// Buscar por campo
db.curso.find({ nombre: "Probabilidad II" });

// Múltiples condiciones (AND implícito)
db.curso.find({ creditos: 10, nombre: "Probabilidad II" });

// Buscar documentos anidados
db.curso.find({ "horas.practica": 4 });

// Buscar anidado con AND
db.curso.find({
  "horas.practica": 4,
  creditos: 10
});

// findOne
db.curso.findOne({ creditos: 12 });

// ===============================================================
//                6. PROYECCIONES
// ===============================================================

// Incluir campos
db.curso.find(
  {},
  { nombre: 1, creditos: 1 }
);

// Excluir campos
db.curso.find(
  {},
  { _id: 0, creditos: 1 }
);

// ===============================================================
//                7. ORDENAR, LIMITAR Y CONTAR
// ===============================================================

// Orden ascendente
db.curso.find().sort({ nombre: 1 });

// Orden descendente
db.curso.find().sort({ creditos: -1 });

// Ordenar por varios campos
db.curso.find().sort({ creditos: -1, nombre: 1 });

// Limitar resultados
db.curso.find().limit(2);

// Contar documentos
db.curso.count();

// Contar con filtro
db.curso.count({ creditos: { $gt: 8 } });

// ===============================================================
//             8. JAVASCRIPT EN MONGODB (BUCLES)
// ===============================================================

for (var i = 1; i <= 10; i++) {
  db.estudiantes.insert({
    nombre: "Estudiante " + i,
    codigo: 1000 + i,
    promedio: Math.random() * 5
  });
}

// ===============================================================
//                  9. UPDATES ($set, $inc, etc.)
// ===============================================================

// Agregar campos
db.curso.update(
  { nombre: "Probabilidad II" },
  {
    $set: {
      departamento: "Estadística",
      semestre: 4,
      activo: true
    }
  }
);

// Modificar valor existente
db.curso.update(
  { nombre: "Bases de Datos" },
  {
    $set: {
      creditos: 15,
      "horas.teoria": 5,
      "horas.practica": 10,
      actualizado: new Date()
    }
  }
);

// Incrementar valores numéricos
db.curso.update(
  { nombre: "Probabilidad II" },
  { $inc: { creditos: 2 } }
);

// Multiplicar valores numéricos
db.estudiantes.update(
  { codigo: 1001 },
  { $mul: { promedio: 1.1 } }
);

// Establecer máximo
db.estudiantes.update(
  { codigo: 1001 },
  { $max: { notaMaxima: 4.5 } }
);

// Renombrar campos
db.curso.update(
  { nombre: "Probabilidad II" },
  { $rename: { creditos: "numCreditos" } }
);

// Borrar campos ($unset)
db.curso.update(
  { nombre: "Probabilidad II" },
  { $unset: { departamento: "" } }
);

// ===============================================================
//                   10. DELETE / REMOVE
// ===============================================================

// Eliminar documentos por criterio
db.curso.remove({ nombre: "Bases de Datos" });

// Eliminar solo el primero
db.curso.removeOne({ creditos: 10 });

// Vaciar colección
db.curso.remove({});

// ===============================================================
//         11. OPERADORES DE COMPARACIÓN Y LÓGICOS
// ===============================================================

// > mayor que
db.curso.find({ creditos: { $gt: 10 } });

// >= mayor o igual
db.curso.find({ creditos: { $gte: 10 } });

// < menor que
db.curso.find({ creditos: { $lt: 10 } });

// != no igual
db.curso.find({ nombre: { $ne: "Probabilidad II" } });

// IN
db.curso.find({ creditos: { $in: [8, 10, 12] } });

// AND lógico
db.curso.find({
  $and: [
    { creditos: { $gte: 10 } },
    { "horas.practica": { $gte: 4 } }
  ]
});

// OR lógico
db.curso.find({
  $or: [
    { creditos: 10 },
    { creditos: 12 }
  ]
});

// NOT
db.curso.find({
  creditos: { $not: { $lte: 8 } }
});

// ===============================================================
//                  12. ARRAYS ($push, $pull...)
// ===============================================================

// Consultar array
db.curso.find({ temas: "Probabilidad" });

// Buscar varios valores
db.curso.find({
  temas: { $all: ["Probabilidad", "Distribuciones"] }
});

// Tamaño del array
db.curso.find({ temas: { $size: 2 } });

// elemMatch
db.estudiantes.find({
  notas: { $elemMatch: { $gte: 4.0, $lte: 5.0 } }
});

// Agregar elemento
db.curso.update(
  { nombre: "Probabilidad II" },
  { $push: { temas: "Distribuciones" } }
);

// Eliminar elemento
db.curso.update(
  { nombre: "Probabilidad II" },
  { $pull: { temas: "Distribuciones" } }
);

// Agregar sin duplicar
db.curso.update(
  { nombre: "Probabilidad II" },
  { $addToSet: { temas: "Probabilidad" } }
);

// POP: quitar primero o último
db.curso.update(
  { nombre: "Probabilidad II" },
  { $pop: { temas: 1 } } // 1 último -1 primero
);

// ===============================================================
//                  13. ÍNDICES
// ===============================================================

// Índice simple
db.curso.createIndex({ nombre: 1 });

// Índice compuesto
db.curso.createIndex({ creditos: 1, nombre: 1 });

// Ver índices
db.curso.getIndexes();

// ===============================================================
//                  14. ÍNDICES DE TEXTO
// ===============================================================

db.curso.createIndex({
  descripcion: "text",
  nombre: "text"
});

// Búsqueda de texto completo
db.curso.find({
  $text: { $search: "probabilidad estadística" }
});

// Búsqueda exacta
db.curso.find({
  $text: { $search: "\"probabilidad condicional\"" }
});

// ===============================================================
//        15. VALIDACIÓN DE ESQUEMA (JSON SCHEMA)
// ===============================================================

db.createCollection("usuarios", {
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["nombre", "email"],
      properties: {
        nombre: { bsonType: "string" },
        email: { bsonType: "string" },
        edad: { bsonType: "int", minimum: 0 }
      }
    }
  }
});

// ===============================================================
//                    16. AGREGACIONES
// ===============================================================

// Ejemplo de pipeline
db.curso.aggregate([
  { $match: { creditos: { $gte: 10 } } },
  {
    $group: {
      _id: "$nombre",
      total_creditos: { $sum: "$creditos" },
      cursos: { $sum: 1 }
    }
  },
  { $sort: { total_creditos: -1 } }
]);

// ===============================================================
//                      FIN DEL SCRIPT
// ===============================================================
