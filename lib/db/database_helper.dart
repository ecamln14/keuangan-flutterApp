import 'package:sqflite/sqflite.dart';
// ignore: depend_on_referenced_packages
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    return _database ??= await initDB();
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'fintrack.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transaksi (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kategori TEXT,
            nominal INTEGER
          )
        ''');
      },
    );
  }

  Future<int> insertTransaksi(Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert('transaksi', data);
  }

  Future<int> getTotalByKategori(String kategori) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(nominal) as total FROM transaksi WHERE kategori = ?',
      [kategori],
    );
    return result.first['total'] != null ? result.first['total'] as int : 0;
  }
}
