import 'package:flutter/material.dart';
import '../datos/base_datos.dart';

class FormularioEstudiante extends StatefulWidget {
  final Map<String, Object?>? estudiante;
  const FormularioEstudiante({super.key, this.estudiante});

  @override
  State<FormularioEstudiante> createState() => _FormularioEstudianteState();
}

class _FormularioEstudianteState extends State<FormularioEstudiante> {
  final formularioKey = GlobalKey<FormState>();
  final matriculaController = TextEditingController();
  final nombreController = TextEditingController();
  final carreraController = TextEditingController();
  final semestreController = TextEditingController();
  final db = BaseDatos.instancia;
  bool guardando = false;

  @override
  void initState() {
    super.initState();
    final estudiante = widget.estudiante;
    if (estudiante != null) {
      matriculaController.text = estudiante['matricula'] as String;
      nombreController.text = estudiante['nombre'] as String;
      carreraController.text = estudiante['carrera'] as String;
      semestreController.text = estudiante['semestre'].toString();
    }
  }

  @override
  void dispose() {
    matriculaController.dispose();
    nombreController.dispose();
    carreraController.dispose();
    semestreController.dispose();
    super.dispose();
  }

  Future<void> guardar() async {
    if (!formularioKey.currentState!.validate()) return;
    setState(() => guardando = true);
    final datos = <String, Object?>{
      'matricula': matriculaController.text.trim(),
      'nombre': nombreController.text.trim(),
      'carrera': carreraController.text.trim(),
      'semestre': int.parse(semestreController.text.trim()),
    };
    try {
      if (widget.estudiante == null) {
        await db.insertarEstudiante(datos);
      } else {
        await db.actualizarEstudiante(widget.estudiante!['id'] as int, datos);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e')),
      );
      setState(() => guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esNuevo = widget.estudiante == null;
    return Scaffold(
      appBar: AppBar(
        title: Text(esNuevo ? 'Nuevo estudiante' : 'Editar estudiante'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formularioKey,
          child: ListView(
            children: [
              TextFormField(
                controller: matriculaController,
                decoration: const InputDecoration(
                  labelText: 'Matrícula',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa la matrícula'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre completo',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa el nombre'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: carreraController,
                decoration: const InputDecoration(
                  labelText: 'Carrera',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                ),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Ingresa la carrera'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: semestreController,
                decoration: const InputDecoration(
                  labelText: 'Semestre',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Ingresa el semestre';
                  final n = int.tryParse(v.trim());
                  if (n == null || n <= 0) return 'Ingresa un semestre válido';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: guardando ? null : guardar,
                icon: const Icon(Icons.save),
                label: Text(guardando ? 'Guardando...' : 'Guardar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

