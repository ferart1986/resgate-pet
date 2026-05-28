import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'denuncia_model.dart';

class DatabaseHelper {
  // Singleton
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('denuncias.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  // Criação da tabela
  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE denuncias (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nome TEXT NOT NULL,
        endereco TEXT NOT NULL,
        telefone TEXT NOT NULL,
        denuncia TEXT NOT NULL,
        fotoPath TEXT NOT NULL
      )
    ''');
  }

  // Método para Inserir Denúncia
  Future<int> insertDenuncia(DenunciaModel denuncia) async {
    final db = await instance.database;
    return await db.insert('denuncias', denuncia.toMap());
  }

  // Método para Listar todas as Denúncias
  Future<List<DenunciaModel>> getAllDenuncias() async {
    final db = await instance.database;
    final result = await db.query('denuncias', orderBy: 'id DESC');

    return result.map((json) => DenunciaModel.fromMap(json)).toList();
  }

  // Fechar o banco (opcional)
  Future close() async {
    final db = await instance.database;
    db.close();
  }
}