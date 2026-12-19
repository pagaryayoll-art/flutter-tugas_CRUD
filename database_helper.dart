import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'pengeluaran.dart';

class DatabaseHelper {
  static final instance = DatabaseHelper._();
  DatabaseHelper._();

  sqflite.Database? _db;

  Future<sqflite.Database> get db async {
    return _db ??= await sqflite.openDatabase(
      join(await sqflite.getDatabasesPath(), 'pengeluaran.db'),
      version: 1,
      onCreate: (db, version) => db.execute(
        '''
        CREATE TABLE pengeluaran (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nama TEXT,
          nominal INTEGER,
          kategori TEXT,
          tanggal TEXT
        )
        ''',
      ),
    );
  }

  // CREATE: menambahkan data baru
  Future<void> create(Pengeluaran item) async {
    await (await db).insert('pengeluaran', item.toMap());
  }

  // READ: mengambil semua data
  Future<List<Pengeluaran>> readAll() async {
    final rows = await (await db).query('pengeluaran', orderBy: 'id DESC');
    return rows.map(Pengeluaran.fromMap).toList();
  }

  // UPDATE: mengubah data berdasarkan id
  Future<void> update(Pengeluaran item) async {
    await (await db).update(
      'pengeluaran',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  // DELETE: menghapus data berdasarkan id
  Future<void> delete(int id) async {
    await (await db).delete(
      'pengeluaran',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}