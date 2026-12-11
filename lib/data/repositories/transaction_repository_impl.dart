import '../../domain/entities/transaction_entry.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/app_database.dart';
import '../models/transaction_mapper.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  TransactionRepositoryImpl(this._database);

  final AppDatabase _database;
  static const _table = AppDatabase.tableTransactions;

  @override
  Future<List<TransactionEntry>> getAll() async {
    final db = await _database.database;
    final rows = await db.query(_table, orderBy: 'date DESC, id DESC');
    return rows.map(transactionFromMap).toList();
  }

  @override
  Future<void> add(TransactionEntry entry) async {
    final db = await _database.database;
    await db.insert(_table, entry.toMap());
  }

  @override
  Future<void> update(TransactionEntry entry) async {
    final db = await _database.database;
    await db.update(_table, entry.toMap(), where: 'id = ?', whereArgs: [entry.id]);
  }

  @override
  Future<void> delete(int id) async {
    final db = await _database.database;
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
