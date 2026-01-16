import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/forraje_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'forraje_app.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE forrajes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tipoForraje TEXT NOT NULL,
        numeroMuestreo INTEGER NOT NULL,
        pesoConstanteBolsa REAL NOT NULL,
        muestraForrajeVerde REAL NOT NULL,
        muestraForrajeSMS REAL NOT NULL,
        muestraForrajeConstante REAL NOT NULL,
        observaciones TEXT,
        fechaRegistro TEXT NOT NULL
      )
    ''');
  }

  // Insertar un nuevo forraje
  Future<int> insertForraje(Forraje forraje) async {
    final db = await database;
    return await db.insert('forrajes', {
      'tipoForraje': forraje.tipoForraje,
      'numeroMuestreo': forraje.numeroMuestreo,
      'pesoConstanteBolsa': forraje.pesoConstanteBolsa,
      'muestraForrajeVerde': forraje.muestraForrajeVerde,
      'muestraForrajeSMS': forraje.muestraForrajeSMS,
      'muestraForrajeConstante': forraje.muestraForrajeConstante,
      'observaciones': forraje.observaciones,
      'fechaRegistro': forraje.fechaRegistro.toIso8601String(),
    });
  }

  // Obtener todos los forrajes
  Future<List<Forraje>> getAllForrajes() async {
    final db = await database;
    final maps = await db.query('forrajes', orderBy: 'fechaRegistro DESC');
    return List.generate(maps.length, (i) => Forraje.fromJson(maps[i]));
  }

  // Eliminar un forraje
  Future<int> deleteForraje(int id) async {
    final db = await database;
    return await db.delete('forrajes', where: 'id = ?', whereArgs: [id]);
  }

  // Actualizar un forraje
  Future<int> updateForraje(Forraje forraje) async {
    final db = await database;
    return await db.update(
      'forrajes',
      {
        'tipoForraje': forraje.tipoForraje,
        'numeroMuestreo': forraje.numeroMuestreo,
        'pesoConstanteBolsa': forraje.pesoConstanteBolsa,
        'muestraForrajeVerde': forraje.muestraForrajeVerde,
        'muestraForrajeSMS': forraje.muestraForrajeSMS,
        'muestraForrajeConstante': forraje.muestraForrajeConstante,
        'observaciones': forraje.observaciones,
        'fechaRegistro': forraje.fechaRegistro.toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [forraje.id],
    );
  }
}
