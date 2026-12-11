import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/logic/budget_status.dart';

Color budgetColor(BuildContext context, BudgetLevel level) => switch (level) {
      BudgetLevel.safe => Theme.of(context).colorScheme.primary,
      BudgetLevel.warning => Colors.orange.shade700,
      BudgetLevel.over => AppColors.expense,
    };

class BudgetProgressRow extends StatelessWidget {
  const BudgetProgressRow({super.key, required this.status});

  final BudgetStatus status;

  @override
  Widget build(BuildContext context) {
    final color = budgetColor(context, status.level);
    final text = Theme.of(context).textTheme;
    final note = status.level == BudgetLevel.over
        ? 'Melebihi ${CurrencyFormatter.format(-status.remaining)}'
        : 'Sisa ${CurrencyFormatter.format(status.remaining)}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(status.category, style: text.bodyLarge),
              Text(
                '${(status.ratio * 100).round()}%',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: status.ratio.clamp(0.0, 1.0).toDouble(),
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 4),
          Text(
            '${CurrencyFormatter.format(status.spent)} dari ${CurrencyFormatter.format(status.limit)} • $note',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}