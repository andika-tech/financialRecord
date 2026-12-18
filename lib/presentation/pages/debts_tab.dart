import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/debt.dart';
import '../../domain/logic/debt_calculator.dart';
import '../providers/debt_providers.dart';
import '../widgets/debt_tile.dart';

class DebtsTab extends ConsumerWidget {
  const DebtsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final direction = ref.watch(debtDirectionProvider);
    final totals = ref.watch(debtTotalsProvider);
    final debts = DebtCalculator.sorted(
      ref.watch(debtsProvider).where((d) => d.direction == direction),
    );
    final isBorrowed = direction == DebtDirection.borrowed;
    final total = isBorrowed ? totals.iOwe : totals.owedToMe;
    final color = isBorrowed ? AppColors.expense : AppColors.income;
    final text = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      children: [
        SegmentedButton<DebtDirection>(
          segments: const [
            ButtonSegment(
              value: DebtDirection.borrowed,
              label: Text('Utang saya'),
              icon: Icon(Icons.arrow_upward),
            ),
            ButtonSegment(
              value: DebtDirection.lent,
              label: Text('Piutang'),
              icon: Icon(Icons.arrow_downward),
            ),
          ],
          selected: {direction},
          onSelectionChanged: (s) =>
              ref.read(debtDirectionProvider.notifier).set(s.first),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isBorrowed ? 'Sisa yang harus saya bayar' : 'Sisa yang harus dibayar ke saya',
                  style: text.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  CurrencyFormatter.format(total),
                  style: text.headlineMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (debts.isEmpty)
          Padding(
            padding: const EdgeInsets.all(32),
            child: Center(
              child: Text(
                isBorrowed
                    ? 'Belum ada utang tercatat.\nKetuk "Tambah utang" untuk mulai.'
                    : 'Belum ada piutang tercatat.\nKetuk "Tambah utang" untuk mulai.',
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          for (final d in debts) DebtTile(debt: d),
      ],
    );
  }
}