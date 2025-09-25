import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class TransactionManager {
  late Database db;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'rural_secure.db');

    db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE transactions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            recipient TEXT,
            amount REAL,
            timestamp TEXT,
            synced INTEGER
          )
        ''');
      },
    );
  }

  Future<void> logTransaction(String recipient, double amount) async {
    final timestamp = DateTime.now().toIso8601String();
    await db.insert('transactions', {
      'recipient': recipient,
      'amount': amount,
      'timestamp': timestamp,
      'synced': 0,
    });
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    return await db.query('transactions', orderBy: 'timestamp DESC');
  }

  Future<void> markSynced(int id) async {
    await db.update(
      'transactions',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteAll() async {
    await db.delete('transactions');
  }
}
