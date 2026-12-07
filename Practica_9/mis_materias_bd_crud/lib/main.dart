import 'package:flutter/material.dart';
import 'datos/base_datos.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final materiaController = TextEditingController();
  final db = BaseDatos.instancia;

  List<Map<String, Object?>> materias = [];

  @override
  void initState() {
    super.initState();
    cargarMaterias();
  }

  Future<void> cargarMaterias() async {
    final datos = await db.consultarMaterias();
    if (!mounted) return;
    setState(() {
      materias = datos;
    });
  }

  Future<void> agregarMateria() async {
    final nombre = materiaController.text.trim();
    if (nombre.isEmpty) return;
    await db.insertarMateria(nombre);
    materiaController.clear();
    await cargarMaterias();
  }

  Future<void> editarMateria(
    BuildContext contexto,
    int id,
    String nombreActual,
  ) async {
    String nuevoNombre = nombreActual;

    final resultado = await showDialog<String>(
      context: contexto,
      builder: (contextoDialogo) {
        return AlertDialog(
          title: const Text('Editar materia'),
          content: TextFormField(
            initialValue: nombreActual,
            decoration: const InputDecoration(
              labelText: 'Nombre de la materia',
              border: OutlineInputBorder(),
            ),
            onChanged: (valor) {
              nuevoNombre = valor;
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(contextoDialogo);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  contextoDialogo,
                  nuevoNombre.trim(),
                );
              },
              child: const Text('Guardar cambios'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (resultado != null && resultado.isNotEmpty) {
      await db.actualizarMateria(id, resultado);
      await cargarMaterias();
    }
  }

  Future<void> confirmarEliminar(
    BuildContext contexto,
    int id,
    String nombre,
  ) async {
    final confirmar = await showDialog<bool>(
      context: contexto,
      builder: (contextoDialogo) {
        return AlertDialog(
          title: const Text('Eliminar materia'),
          content: Text(
            '¿Estás seguro de que deseas eliminar "$nombre"?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(contextoDialogo, false);
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(contextoDialogo, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (confirmar == true) {
      await db.eliminarMateria(id);
      await cargarMaterias();
    }
  }

  @override
  void dispose() {
    materiaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Mis materias BD (CRUD)'),
          backgroundColor: Colors.deepPurple,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.school,
                size: 65,
                color: Colors.deepPurple,
              ),
              const SizedBox(height: 15),
              TextField(
                controller: materiaController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la materia',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: agregarMateria,
                child: const Text('Guardar materia'),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: materias.isEmpty
                    ? const Center(child: Text('No hay materias guardadas.'))
                    : ListView.builder(
                        itemCount: materias.length,
                        itemBuilder: (context, index) {
                          final materia = materias[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.book),
                              title: Text(materia['nombre'] as String),
                              subtitle: Text('ID: ${materia['id']}'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit, color: Colors.blue),
                                    onPressed: () {
                                      editarMateria(
                                        context,
                                        materia['id'] as int,
                                        materia['nombre'] as String,
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () {
                                      confirmarEliminar(
                                        context,
                                        materia['id'] as int,
                                        materia['nombre'] as String,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

