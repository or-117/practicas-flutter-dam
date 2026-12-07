import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class BaseDatos {
  static final BaseDatos instancia = BaseDatos._();
  BaseDatos._();
  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    sqfliteFfiInit();
    final factory = databaseFactoryFfi;
    final carpeta = await factory.getDatabasesPath();
    await Directory(carpeta).create(recursive: true);
    final ruta = join(carpeta, 'estudiantes.db');
    _db = await factory.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE estudiantes (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              matricula TEXT NOT NULL UNIQUE,
              nombre TEXT NOT NULL,
              carrera TEXT NOT NULL,
              semestre INTEGER NOT NULL CHECK (semestre > 0)
            )
          ''');
        },
      ),
    );
    return _db!;
  }

  Future<int> insertarEstudiante(Map<String, Object?> estudiante) async {
    final db = await database;
    return db.insert('estudiantes', estudiante);
  }

  Future<List<Map<String, Object?>>> consultarEstudiantes() async {
    final db = await database;
    return db.query('estudiantes', orderBy: 'nombre ASC');
  }

  Future<int> actualizarEstudiante(int id, Map<String, Object?> estudiante) async {
    final db = await database;
    return db.update(
      'estudiantes',
      estudiante,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> eliminarEstudiante(int id) async {
    final db = await database;
    return db.delete(
      'estudiantes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
