import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../providers/providers.dart';

class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.overview});

  final FinanceOverview overview;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fmt = DateFormat('d MMM', 'id_ID');
    final lastDay = overview.cycle.end.subtract(const Duration(days: 1));
    final period = '${fmt.format(overview.cycle.start)} – ${fmt.format(lastDay)}';

    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Saldo total', style: text.labelLarge),
            const SizedBox(height: 4),
            Text(
              CurrencyFormatter.format(overview.totalBalance),
              style: text.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const Divider(height: 32),
            Text('Siklus gajian: $period', style: text.labelLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Pemasukan',
                    value: overview.cycleSummary.income,
                    color: AppColors.income,
                    icon: Icons.arrow_downward,
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Pengeluaran',
                    value: overview.cycleSummary.expense,
                    color: AppColors.expense,
                    icon: Icons.arrow_upward,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color, required this.icon});

  final String label;
  final int value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              Text(
                CurrencyFormatter.format(value),
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
