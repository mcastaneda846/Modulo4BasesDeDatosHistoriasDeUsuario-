/*STREAMHUB - Gestión de contenido y usuarios
Base de Datos NoSQL con MongoDB*/

// SELECCIONAR BASE DE DATOS

db = db.getSiblingDB("StreamHub");

// INSERCIONES (insertMany)

// ---------- CONTENIDOS ----------

db.contenidos.insertMany([
  {
    titulo: "Inception",
    tipo: "pelicula",
    genero: ["Ciencia Ficcion", "Accion"],
    duracion: 148,
    anio: 2010,
    clasificacion: "PG-13",
    disponible: true,
  },
  {
    titulo: "Titanic",
    tipo: "pelicula",
    genero: ["Romance", "Drama"],
    duracion: 195,
    anio: 1997,
    clasificacion: "PG-13",
    disponible: true,
  },
  {
    titulo: "The Godfather",
    tipo: "pelicula",
    genero: ["Drama", "Crimen"],
    duracion: 175,
    anio: 1972,
    clasificacion: "R",
    disponible: true,
  },
  {
    titulo: "Avengers Endgame",
    tipo: "pelicula",
    genero: ["Accion", "Ciencia Ficcion"],
    duracion: 181,
    anio: 2019,
    clasificacion: "PG-13",
    disponible: true,
  },
  {
    titulo: "Stranger Things",
    tipo: "serie",
    genero: ["Drama", "Ciencia Ficcion"],
    temporadas: 4,
    episodiosTotales: 34,
    anio: 2016,
    disponible: true,
  },
  {
    titulo: "Breaking Bad",
    tipo: "serie",
    genero: ["Drama", "Crimen"],
    temporadas: 5,
    episodiosTotales: 62,
    anio: 2008,
    disponible: true,
  },
]);

// ---------- USUARIOS ----------

db.usuarios.insertMany([
  {
    nombre: "Laura Perez",
    email: "laura@email.com",
    edad: 28,
    pais: "Colombia",
    plan: "Premium",
    fechaRegistro: "2024-01-10",
    historial: [
      { titulo: "Inception", progreso: 100 },
      { titulo: "Titanic", progreso: 80 },
      { titulo: "Breaking Bad", progreso: 100 },
    ],
  },
  {
    nombre: "Carlos Gomez",
    email: "carlos@email.com",
    edad: 35,
    pais: "Mexico",
    plan: "Basico",
    fechaRegistro: "2023-11-05",
    historial: [
      { titulo: "Breaking Bad", progreso: 100 },
      { titulo: "Stranger Things", progreso: 100 },
      { titulo: "The Godfather", progreso: 90 },
      { titulo: "Titanic", progreso: 100 },
      { titulo: "Inception", progreso: 100 },
      { titulo: "Avengers Endgame", progreso: 100 },
    ],
  },
  {
    nombre: "Ana Torres",
    email: "ana@email.com",
    edad: 22,
    pais: "Chile",
    plan: "Estandar",
    fechaRegistro: "2024-06-20",
    historial: [{ titulo: "Stranger Things", progreso: 100 }],
  },
]);

// ---------- VALORACIONES ----------

db.valoraciones.insertMany([
  {
    usuarioEmail: "laura@email.com",
    contenidoTitulo: "Inception",
    puntuacion: 5,
    comentario: "Excelente pelicula",
    fecha: "2024-02-01",
  },
  {
    usuarioEmail: "carlos@email.com",
    contenidoTitulo: "Breaking Bad",
    puntuacion: 5,
    comentario: "De las mejores series",
    fecha: "2024-03-10",
  },
  {
    usuarioEmail: "ana@email.com",
    contenidoTitulo: "Stranger Things",
    puntuacion: 4,
    comentario: "Muy entretenida",
    fecha: "2024-04-15",
  },
]);

// ---------- LISTAS ----------

db.listas.insertMany([
  {
    usuarioEmail: "laura@email.com",
    nombreLista: "Favoritas",
    contenidos: ["Inception", "Breaking Bad"],
  },
  {
    usuarioEmail: "carlos@email.com",
    nombreLista: "Para Ver",
    contenidos: ["Avengers Endgame", "The Godfather"],
  },
]);

// CONSULTAS (find con operadores)

db.contenidos.find({ duracion: { $gt: 120 } });

db.contenidos.find({ anio: { $lt: 2000 } });

db.usuarios.find({ pais: { $eq: "Colombia" } });

db.contenidos.find({ genero: { $in: ["Drama", "Crimen"] } });

db.contenidos.find({
  $and: [{ tipo: "pelicula" }, { duracion: { $gt: 150 } }],
});

db.usuarios.find({
  $or: [{ pais: "Colombia" }, { pais: "Mexico" }],
});

db.contenidos.find({
  titulo: { $regex: "the", $options: "i" },
});

db.usuarios.find({
  "historial.5": { $exists: true },
});

// ACTUALIZACIONES

db.usuarios.updateOne(
  { email: "carlos@email.com" },
  { $set: { plan: "Premium" } },
);

db.contenidos.updateMany({ tipo: "serie" }, { $set: { destacado: true } });

// ELIMINACIONES

db.valoraciones.deleteMany({
  puntuacion: { $lt: 3 },
});

// ÍNDICES

db.contenidos.createIndex({ titulo: 1 });
db.contenidos.createIndex({ genero: 1 });
db.contenidos.createIndex({ tipo: 1, anio: -1 });

db.contenidos.getIndexes();

//AGREGACIONES

db.contenidos.aggregate([
  { $unwind: "$genero" },
  {
    $group: {
      _id: "$genero",
      total: { $sum: 1 },
    },
  },
  { $sort: { total: -1 } },
]);

db.valoraciones.aggregate([
  {
    $group: {
      _id: "$contenidoTitulo",
      promedio: { $avg: "$puntuacion" },
      totalValoraciones: { $sum: 1 },
    },
  },
  { $sort: { promedio: -1 } },
]);
