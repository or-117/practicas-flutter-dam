import 'package:flutter/material.dart';
import 'pantallas/pantalla_perfil.dart';
import 'pantallas/pantalla_acerca_de.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi aplicación universitaria',
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Mi app universitaria - Informática'),
          backgroundColor: Colors.indigo,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.computer, size: 80, color: Colors.indigo),
              const SizedBox(height: 20),
              const Text(
                '¡Bienvenido/a!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              const Text(
                'Mi primera app con varias pantallas',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PantallaPerfil(
                        nombre: 'María López',
                      ),
                    ),
                  );
                },
                child: const Text('Ver mi perfil'),
              ),
              const SizedBox(height: 15),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PantallaAcercaDe(),
                    ),
                  );
                },
                child: const Text('Acerca de'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


