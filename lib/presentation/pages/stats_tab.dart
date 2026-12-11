import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/transaction_entry.dart';
import '../../domain/logic/balance_calculator.dart';
import '../providers/providers.dart';
import '../widgets/cycle_selector.dart';

final _palette = <Color>[
  Colors.teal.shade600,
  Colors.orange.shade600,
  Colors.indigo.shade400,
  Colors.pink.shade400,
  Colors.amber.shade700,
  Colors.cyan.shade600,
  Colors.deepPurple.shade400,
  Colors.brown.shade400,
];

class StatsTab extends ConsumerStatefulWidget {
  const StatsTab({super.key});

  @override
  ConsumerState<StatsTab> createState() => _StatsTabState();
}

class _StatsTabState extends ConsumerState<StatsTab> {
  TransactionType _type = TransactionType.expense;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(cycleTransactionsProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        const CycleSelector(),
        const SizedBox(height: 8),
        SegmentedButton<TransactionType>(
          segments: const [
            ButtonSegment(value: TransactionType.expense, label: Text('Pengeluaran')),
            ButtonSegment(value: TransactionType.income, label: Text('Pemasukan')),
          ],
          selected: {_type},
          onSelectionChanged: (s) => setState(() => _type = s.first),
        ),
        const SizedBox(height: 16),
        async.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat data: $e')),
          data: (items) => _buildChart(context, items),
        ),
      ],
    );
  }

  Widget _buildChart(BuildContext context, List<TransactionEntry> items) {
    final totals = BalanceCalculator.byCategory(items, _type);
    if (totals.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('Belum ada data di siklus ini.')),
      );
    }
    final sum = totals.fold<int>(0, (a, b) => a + b.amount);
    final text = Theme.of(context).textTheme;

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              sections: [
                for (var i = 0; i < totals.length; i++)
                  PieChartSectionData(
                    value: totals[i].amount.toDouble(),
                    color: _palette[i % _palette.length],
                    radius: 56,
                    title: totals[i].amount / sum >= 0.08
                        ? '${(totals[i].amount / sum * 100).round()}%'
                        : '',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Total', style: text.labelLarge),
        Text(
          CurrencyFormatter.format(sum),
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < totals.length; i++)
          ListTile(
            dense: true,
            leading: Icon(Icons.circle, size: 16, color: _palette[i % _palette.length]),
            title: Text(totals[i].category),
            subtitle: Text('${(totals[i].amount / sum * 100).toStringAsFixed(1)}%'),
            trailing: Text(
              CurrencyFormatter.format(totals[i].amount),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ],
    );
  }
}