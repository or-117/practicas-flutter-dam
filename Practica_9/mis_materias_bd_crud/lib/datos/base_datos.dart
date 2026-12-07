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
    final ruta = join(carpeta, 'materias.db');
    _db = await factory.openDatabase(
      ruta,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE materias (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nombre TEXT NOT NULL
            )
          ''');
        },
      ),
    );
    return _db!;
  }

  Future<int> insertarMateria(String nombre) async {
    final db = await database;
    return db.insert('materias', {'nombre': nombre});
  }

  Future<List<Map<String, Object?>>> consultarMaterias() async {
    final db = await database;
    return db.query('materias', orderBy: 'id DESC');
  }

  Future<int> actualizarMateria(int id, String nombre) async {
    final db = await database;
    return db.update(
      'materias',
      {'nombre': nombre},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> eliminarMateria(int id) async {
    final db = await database;
    return db.delete(
      'materias',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
