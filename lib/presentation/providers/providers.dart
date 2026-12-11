import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/datasources/app_database.dart';
import '../../data/repositories/transaction_repository_impl.dart';
import '../../domain/entities/transaction_entry.dart';
import '../../domain/logic/balance_calculator.dart';
import '../../domain/logic/pay_cycle.dart';
import '../../domain/repositories/transaction_repository.dart';

/// Di-override di main() dengan instance SharedPreferences yang sudah siap.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider di main()'),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepositoryImpl(AppDatabase.instance),
);

class TransactionsNotifier extends AsyncNotifier<List<TransactionEntry>> {
  TransactionRepository get _repo => ref.read(transactionRepositoryProvider);

  @override
  Future<List<TransactionEntry>> build() => _repo.getAll();

  Future<void> _refreshAfter(Future<void> Function() action) async {
    await action();
    state = AsyncData(await _repo.getAll());
  }

  Future<void> add(TransactionEntry e) => _refreshAfter(() => _repo.add(e));
  Future<void> edit(TransactionEntry e) => _refreshAfter(() => _repo.update(e));
  Future<void> delete(int id) => _refreshAfter(() => _repo.delete(id));
}

final transactionsProvider =
    AsyncNotifierProvider<TransactionsNotifier, List<TransactionEntry>>(
  TransactionsNotifier.new,
);

/// Tanggal gajian (1-31), tersimpan di SharedPreferences.
class PaydayNotifier extends Notifier<int> {
  static const _key = 'payday_day';

  @override
  int build() => ref.read(sharedPreferencesProvider).getInt(_key) ?? 25;

  void set(int day) {
    state = day;
    ref.read(sharedPreferencesProvider).setInt(_key, day);
    ref.read(cycleOffsetProvider.notifier).reset();
  }
}

final paydayProvider = NotifierProvider<PaydayNotifier, int>(PaydayNotifier.new);

/// 0 = siklus saat ini, -1 = siklus sebelumnya, dst.
class CycleOffsetNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void previous() => state = state - 1;
  void next() {
    if (state < 0) state = state + 1;
  }

  void reset() => state = 0;
}

final cycleOffsetProvider =
    NotifierProvider<CycleOffsetNotifier, int>(CycleOffsetNotifier.new);

final selectedCycleProvider = Provider<PayCycle>((ref) {
  final payday = ref.watch(paydayProvider);
  final offset = ref.watch(cycleOffsetProvider);
  var cycle = PayCycle.of(DateTime.now(), payday);
  for (var i = 0; i < -offset; i++) {
    cycle = cycle.previous(payday);
  }
  return cycle;
});

/// Transaksi yang jatuh di siklus terpilih.
final cycleTransactionsProvider =
    Provider<AsyncValue<List<TransactionEntry>>>((ref) {
  final cycle = ref.watch(selectedCycleProvider);
  return ref
      .watch(transactionsProvider)
      .whenData((all) => all.where((t) => cycle.contains(t.date)).toList());
});

class FinanceOverview {
  const FinanceOverview({
    required this.totalBalance,
    required this.cycleSummary,
    required this.cycle,
    required this.cycleRecent,
  });

  final int totalBalance;
  final FinanceSummary cycleSummary;
  final PayCycle cycle;
  final List<TransactionEntry> cycleRecent;
}

final overviewProvider = Provider<AsyncValue<FinanceOverview>>((ref) {
  final cycle = ref.watch(selectedCycleProvider);
  return ref.watch(transactionsProvider).whenData((all) {
    final inCycle = all.where((t) => cycle.contains(t.date)).toList();
    return FinanceOverview(
      totalBalance: BalanceCalculator.summarize(all).balance,
      cycleSummary: BalanceCalculator.summarize(inCycle),
      cycle: cycle,
      cycleRecent: inCycle.take(5).toList(),
    );
  });
});