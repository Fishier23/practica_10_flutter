import '../database/database_helper.dart';
import '../models/estudiante.dart';

class EstudianteRepository {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  // 1. Registrar estudiante
  Future<int> insertarEstudiante(Estudiante estudiante) async {
    final db = await _dbHelper.database;
    return await db.insert('estudiantes', estudiante.toMap());
  }

  // 2. Listar estudiantes ordenados alfabéticamente
  Future<List<Estudiante>> obtenerEstudiantes() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'estudiantes',
      orderBy: 'nombres_apellidos ASC',
    );
    return maps.map((map) => Estudiante.fromMap(map)).toList();
  }

  // 3. Buscar estudiante por nombre o código
  Future<List<Estudiante>> buscarEstudiantes(String criterio) async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'estudiantes',
      where: 'nombres_apellidos LIKE ? OR CAST(codigo AS TEXT) LIKE ?',
      whereArgs: ['%$criterio%', '%$criterio%'],
      orderBy: 'nombres_apellidos ASC',
    );
    return maps.map((map) => Estudiante.fromMap(map)).toList();
  }

  // 4. Actualizar estudiante
  Future<int> actualizarEstudiante(Estudiante estudiante) async {
    final db = await _dbHelper.database;
    return await db.update(
      'estudiantes',
      estudiante.toMap(),
      where: 'codigo = ?',
      whereArgs: [estudiante.codigo],
    );
  }

  // 5. Eliminar estudiante
  Future<int> eliminarEstudiante(int codigo) async {
    final db = await _dbHelper.database;
    return await db.delete(
      'estudiantes',
      where: 'codigo = ?',
      whereArgs: [codigo],
    );
  }
}