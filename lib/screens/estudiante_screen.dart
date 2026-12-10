import 'package:flutter/material.dart';
import '../controllers/estudiante_controller.dart';
import '../models/estudiante.dart';

class EstudianteScreen extends StatefulWidget {
  const EstudianteScreen({super.key});

  @override
  State<EstudianteScreen> createState() => _EstudianteScreenState();
}

class _EstudianteScreenState extends State<EstudianteScreen> {
  final EstudianteController _controller = EstudianteController();
  final TextEditingController _busquedaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _controller.cargarEstudiantes();
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    _controller.dispose();
    super.dispose();
  }

  // Formulario modal para Registrar o Actualizar
  void _mostrarFormulario({Estudiante? estudiante}) {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController(text: estudiante?.nombresApellidos ?? '');
    final edadCtrl = TextEditingController(text: estudiante?.edad.toString() ?? '');
    final carreraCtrl = TextEditingController(text: estudiante?.carrera ?? '');
    final celularCtrl = TextEditingController(text: estudiante?.celular ?? '');

    final esEdicion = estudiante != null;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(esEdicion ? 'Actualizar Estudiante' : 'Registrar Estudiante'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (esEdicion)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text(
                      'Código: #${estudiante.codigo}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                    ),
                  ),
                TextFormField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombres y apellidos',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Ingrese nombres y apellidos' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: edadCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Edad',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.cake),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Ingrese la edad';
                    final edad = int.tryParse(v);
                    if (edad == null || edad <= 0 || edad > 120) return 'Edad inválida';
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: carreraCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Carrera profesional',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.school),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? 'Ingrese la carrera' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: celularCtrl,
                  keyboardType: TextInputType.phone,
                  maxLength: 9,
                  decoration: const InputDecoration(
                    labelText: 'Número de celular',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Ingrese el celular';
                    if (v.trim().length < 9) return 'Debe tener 9 dígitos';
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (formKey.currentState!.validate()) {
                final nuevoEstudiante = Estudiante(
                  codigo: estudiante?.codigo,
                  nombresApellidos: nombreCtrl.text.trim(),
                  edad: int.parse(edadCtrl.text.trim()),
                  carrera: carreraCtrl.text.trim(),
                  celular: celularCtrl.text.trim(),
                );

                if (esEdicion) {
                  await _controller.editarEstudiante(nuevoEstudiante);
                } else {
                  await _controller.agregarEstudiante(nuevoEstudiante);
                }

                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(esEdicion
                          ? 'Estudiante actualizado correctamente'
                          : 'Estudiante registrado correctamente'),
                    ),
                  );
                }
              }
            },
            child: Text(esEdicion ? 'Actualizar' : 'Guardar'),
          ),
        ],
      ),
    );
  }

  // Diálogo de confirmación para Eliminar
  void _confirmarEliminacion(Estudiante estudiante) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
          '¿Estás seguro de que deseas eliminar a ${estudiante.nombresApellidos} (Código: ${estudiante.codigo})?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              await _controller.borrarEstudiante(estudiante.codigo!);
              if (context.mounted) {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Estudiante eliminado')),
                );
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Estudiantes'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Barra de búsqueda por nombre o código
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _busquedaController,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre o código',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _busquedaController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _busquedaController.clear();
                          _controller.cargarEstudiantes();
                          setState(() {});
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onChanged: (valor) {
                _controller.buscar(valor);
                setState(() {});
              },
            ),
          ),
          // Lista de estudiantes
          Expanded(
            child: ListenableBuilder(
              listenable: _controller,
              builder: (context, _) {
                if (_controller.cargando) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (_controller.estudiantes.isEmpty) {
                  return const Center(
                    child: Text(
                      'No hay estudiantes registrados.',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _controller.estudiantes.length,
                  itemBuilder: (context, index) {
                    final est = _controller.estudiantes[index];
                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          child: Text('${est.codigo}'),
                        ),
                        title: Text(
                          est.nombresApellidos,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Carrera: ${est.carrera}'),
                            Text('Edad: ${est.edad} años  |  Cel: ${est.celular}'),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.orange),
                              tooltip: 'Editar',
                              onPressed: () => _mostrarFormulario(estudiante: est),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Eliminar',
                              onPressed: () => _confirmarEliminacion(est),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
    );
  }
}