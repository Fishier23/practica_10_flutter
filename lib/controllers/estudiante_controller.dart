import 'package:flutter/material.dart';
import '../models/estudiante.dart';
import '../repositories/estudiante_repository.dart';

class EstudianteController extends ChangeNotifier {
  final EstudianteRepository _repository = EstudianteRepository();
  List<Estudiante> estudiantes = [];
  bool cargando = false;

  Future<void> cargarEstudiantes() async {
    cargando = true;
    notifyListeners();
    estudiantes = await _repository.obtenerEstudiantes();
    cargando = false;
    notifyListeners();
  }

  Future<void> buscar(String query) async {
    if (query.trim().isEmpty) {
      await cargarEstudiantes();
    } else {
      estudiantes = await _repository.buscarEstudiantes(query.trim());
      notifyListeners();
    }
  }

  Future<void> agregarEstudiante(Estudiante estudiante) async {
    await _repository.insertarEstudiante(estudiante);
    await cargarEstudiantes();
  }

  Future<void> editarEstudiante(Estudiante estudiante) async {
    await _repository.actualizarEstudiante(estudiante);
    await cargarEstudiantes();
  }

  Future<void> borrarEstudiante(int codigo) async {
    await _repository.eliminarEstudiante(codigo);
    await cargarEstudiantes();
  }
}