import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final TextEditingController materiaController = TextEditingController();
  List<String> materias = [];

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
          title: const Text('Mis materias (semestre)'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                controller: materiaController,
                decoration: const InputDecoration(
                  labelText: 'Nombre de la materia',
                  prefixIcon: Icon(Icons.book),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () {
                  final nombre = materiaController.text.trim();
                  if (nombre.isNotEmpty) {
                    setState(() => materias.add(nombre));
                    materiaController.clear();
                  }
                },
                child: const Text('Agregar materia'),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: materias.isEmpty
                    ? const Center(
                        child: Text('No hay materias registradas.'),
                      )
                    : ListView.builder(
                        itemCount: materias.length,
                        itemBuilder: (context, index) {
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.teal,
                                foregroundColor: Colors.white,
                                child: Text('${index + 1}'),
                              ),
                              title: Text(materias[index]),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  setState(() => materias.removeAt(index));
                                },
                              ),
                            ),
                          );
                        },
                      ),
              ),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => materias.clear());
                },
                icon: const Icon(Icons.delete_sweep),
                label: const Text('Limpiar lista'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

