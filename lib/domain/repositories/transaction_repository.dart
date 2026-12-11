import '../entities/transaction_entry.dart';

abstract class TransactionRepository {
  /// Diurutkan dari tanggal terbaru.
  Future<List<TransactionEntry>> getAll();
  Future<void> add(TransactionEntry entry);
  Future<void> update(TransactionEntry entry);
  Future<void> delete(int id);
}
