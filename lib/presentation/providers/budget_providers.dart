import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/logic/budget_status.dart';
import 'providers.dart';

/// Batas anggaran per kategori pengeluaran (per siklus gajian).
/// Disimpan sebagai JSON di SharedPreferences.
class BudgetsNotifier extends Notifier<Map<String, int>> {
  static const _key = 'budgets';

  @override
  Map<String, int> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v as int));
    } catch (_) {
      return {};
    }
  }

  /// [amount] <= 0 menghapus anggaran kategori tersebut.
  void setLimit(String category, int amount) {
    final next = Map<String, int>.from(state);
    if (amount <= 0) {
      next.remove(category);
    } else {
      next[category] = amount;
    }
    state = next;
    ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(next));
  }
}

final budgetsProvider =
    NotifierProvider<BudgetsNotifier, Map<String, int>>(BudgetsNotifier.new);

final budgetStatusesProvider = Provider<AsyncValue<List<BudgetStatus>>>((ref) {
  final limits = ref.watch(budgetsProvider);
  return ref
      .watch(cycleTransactionsProvider)
      .whenData((items) => BudgetCalculator.evaluate(limits, items));
});