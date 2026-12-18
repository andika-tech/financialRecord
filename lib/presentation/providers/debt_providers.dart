import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/debt.dart';
import '../../domain/logic/debt_calculator.dart';
import 'providers.dart';

/// Catatan utang dan piutang, disimpan sebagai JSON di SharedPreferences.
class DebtsNotifier extends Notifier<List<Debt>> {
  static const _key = 'debts';

  @override
  List<Debt> build() {
    final raw = ref.read(sharedPreferencesProvider).getString(_key);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((e) => Debt.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  void _persist() {
    ref
        .read(sharedPreferencesProvider)
        .setString(_key, jsonEncode(state.map((d) => d.toJson()).toList()));
  }

  void add(Debt debt) {
    state = [...state, debt];
    _persist();
  }

  void addPayment(String id, int amount, DateTime date) {
    state = [
      for (final d in state) d.id == id ? d.addPayment(amount, date) : d,
    ];
    _persist();
  }

  void remove(String id) {
    state = state.where((d) => d.id != id).toList();
    _persist();
  }
}

final debtsProvider =
    NotifierProvider<DebtsNotifier, List<Debt>>(DebtsNotifier.new);

/// Sisi yang sedang dilihat di tab Utang (juga jadi default form tambah).
class DebtDirectionNotifier extends Notifier<DebtDirection> {
  @override
  DebtDirection build() => DebtDirection.borrowed;

  void set(DebtDirection direction) => state = direction;
}

final debtDirectionProvider =
    NotifierProvider<DebtDirectionNotifier, DebtDirection>(DebtDirectionNotifier.new);

final debtTotalsProvider = Provider<DebtTotals>(
  (ref) => DebtCalculator.totals(ref.watch(debtsProvider)),
);