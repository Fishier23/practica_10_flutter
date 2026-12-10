class Estudiante {
  final int? codigo; // Autogenerado por SQLite
  final String nombresApellidos;
  final int edad;
  final String carrera;
  final String celular;

  Estudiante({
    this.codigo,
    required this.nombresApellidos,
    required this.edad,
    required this.carrera,
    required this.celular,
  });

  // Convierte el objeto Estudiante a un Map para guardar en SQLite
  Map<String, dynamic> toMap() {
    return {
      if (codigo != null) 'codigo': codigo,
      'nombres_apellidos': nombresApellidos,
      'edad': edad,
      'carrera': carrera,
      'celular': celular,
    };
  }

  // Convierte un Map de SQLite a un objeto Estudiante
  factory Estudiante.fromMap(Map<String, dynamic> map) {
    return Estudiante(
      codigo: map['codigo'] as int?,
      nombresApellidos: map['nombres_apellidos'] as String,
      edad: map['edad'] as int,
      carrera: map['carrera'] as String,
      celular: map['celular'] as String,
    );
  }
}