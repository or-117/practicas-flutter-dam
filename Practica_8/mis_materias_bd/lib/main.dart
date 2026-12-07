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
          title: const Text('Mis materias con BD'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const Icon(
                Icons.school,
                size: 65,
                color: Colors.blue,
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
                child: const Text('Guardar en BD'),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: materias.isEmpty
                    ? const Center(child: Text('Aún no hay materias guardadas.'))
                    : ListView.builder(
                        itemCount: materias.length,
                        itemBuilder: (context, index) {
                          final materia = materias[index];
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.book),
                              title: Text(materia['nombre'] as String),
                              subtitle: Text('ID: ${materia['id']}'),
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

