import 'package:flutter/material.dart';
import '../datos/base_datos.dart';
import 'formulario_estudiante.dart';

class ListaEstudiantes extends StatefulWidget {
  const ListaEstudiantes({super.key});

  @override
  State<ListaEstudiantes> createState() => _ListaEstudiantesState();
}

class _ListaEstudiantesState extends State<ListaEstudiantes> {
  final db = BaseDatos.instancia;
  List<Map<String, Object?>> estudiantes = [];

  @override
  void initState() {
    super.initState();
    cargar();
  }

  Future<void> cargar() async {
    final datos = await db.consultarEstudiantes();
    if (!mounted) return;
    setState(() => estudiantes = datos);
  }

  Future<void> abrirFormulario([Map<String, Object?>? estudiante]) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => FormularioEstudiante(estudiante: estudiante),
      ),
    );
    if (resultado == true) {
      await cargar();
    }
  }

  Future<void> confirmarEliminar(Map<String, Object?> estudiante) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (contextoDialogo) {
        return AlertDialog(
          title: const Text('Eliminar estudiante'),
          content: Text('¿Eliminar a "${estudiante['nombre']}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contextoDialogo, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(contextoDialogo, true),
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );
    if (confirmar == true) {
      await db.eliminarEstudiante(estudiante['id'] as int);
      await cargar();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Control de estudiantes'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: estudiantes.isEmpty
          ? const Center(child: Text('No hay estudiantes registrados.'))
          : ListView.builder(
              itemCount: estudiantes.length,
              itemBuilder: (context, index) {
                final e = estudiantes[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      child: Text('${e['semestre']}'),
                    ),
                    title: Text(e['nombre'] as String),
                    subtitle: Text('${e['matricula']} • ${e['carrera']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => abrirFormulario(e),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => confirmarEliminar(e),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => abrirFormulario(),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
    );
  }
}

