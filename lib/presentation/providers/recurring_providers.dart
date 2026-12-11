import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/recurring_rule.dart';
import '../../domain/entities/transaction_entry.dart';
import '../../domain/logic/recurring_generator.dart';
import 'providers.dart';

/// Aturan transaksi berulang, disimpan sebagai JSON di SharedPreferences.
class RecurringNotifier extends Notifier<List<RecurringRule>> {
  static const _key = 'recurring_rules';
  bool _running = false;

  @override
  List<RecurringRule> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => RecurringRule.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(state.map((r) => r.toJson()).toList()));
  }

  Future<void> add(RecurringRule rule) async {
    state = [...state, rule];
    _persist();
    await processDue();
  }

  void remove(String id) {
    state = state.where((r) => r.id != id).toList();
    _persist();
  }

  /// Membuat transaksi untuk semua aturan yang sudah jatuh tempo.
  /// Dipanggil saat aplikasi dibuka dan saat aturan baru ditambahkan.
  Future<void> processDue() async {
    if (_running) return;
    _running = true;
    try {
      await ref.read(transactionsProvider.future);
      final txs = ref.read(transactionsProvider.notifier);
      final payday = ref.read(paydayProvider);
      final today = DateTime.now();

      for (final rule in List.of(state)) {
        final dues = RecurringGenerator.dueDates(rule, today, payday);
        if (dues.isEmpty) continue;
        for (final d in dues) {
          await txs.add(TransactionEntry(
            title: rule.title,
            amount: rule.amount,
            type: rule.type,
            category: rule.category,
            date: d,
          ));
        }
        final key = RecurringGenerator.monthKey(dues.last);
        state = [
          for (final r in state) r.id == rule.id ? r.copyWith(lastGeneratedKey: key) : r,
        ];
        _persist();
      }
    } finally {
      _running = false;
    }
  }
}

final recurringProvider =
    NotifierProvider<RecurringNotifier, List<RecurringRule>>(RecurringNotifier.new);