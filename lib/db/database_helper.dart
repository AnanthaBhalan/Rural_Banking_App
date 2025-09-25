import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> getDB() async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  static Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'ruralsecure.db');
    return await openDatabase(path, version: 1, onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS transactions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          amount TEXT,
          date TEXT,
          status TEXT
        )
      ''');
      await db.execute('CREATE TABLE IF NOT EXISTS pin(hash TEXT)');
    });
  }

  static Future<List<Map<String, dynamic>>> getAllTransactions() async {
    final db = await getDB();
    return await db.query('transactions');
  }

  static Future<List<Map<String, dynamic>>> getFraudTransactions() async {
    final db = await getDB();
    return await db.query('transactions', where: 'status = ?', whereArgs: ['fraud']);
  }

  static Future<void> insertTransaction(String amount, String date, String status) async {
    final db = await getDB();
    await db.insert('transactions', {
      'amount': amount,
      'date': date,
      'status': status,
    });
  }

  static Future<void> savePinHash(String hash) async {
    final db = await getDB();
    await db.delete('pin');
    await db.insert('pin', {'hash': hash});
  }

  static Future<String?> getStoredHash() async {
    final db = await getDB();
    final result = await db.query('pin');
    return result.isNotEmpty ? result.first['hash'] as String : null;
  }

  static Future<void> resetPin() async {
    final db = await getDB();
    await db.delete('pin');
  }
}
