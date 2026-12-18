import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/debt.dart';
import '../pages/debt_detail_page.dart';

class DebtTile extends StatelessWidget {
  const DebtTile({super.key, required this.debt});

  final Debt debt;

  @override
  Widget build(BuildContext context) {
    final color =
        debt.direction == DebtDirection.borrowed ? AppColors.expense : AppColors.income;
    final fmt = DateFormat('d MMM y', 'id_ID');
    final overdue = debt.isOverdue(DateTime.now());
    final text = Theme.of(context).textTheme;
    final due = debt.dueDate;

    return ListTile(
      isThreeLine: true,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DebtDetailPage(debtId: debt.id)),
      ),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Text(
          debt.person.isEmpty ? '?' : debt.person[0].toUpperCase(),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ),
      title: Text(debt.person),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: debt.progress,
            color: color,
            backgroundColor: color.withValues(alpha: 0.15),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
          const SizedBox(height: 4),
          Text(
            debt.isSettled
                ? 'Lunas • ${CurrencyFormatter.format(debt.amount)}'
                : 'Terbayar ${CurrencyFormatter.format(debt.paid)} dari ${CurrencyFormatter.format(debt.amount)}',
            style: text.bodySmall,
          ),
          if (due != null && !debt.isSettled)
            Text(
              overdue
                  ? 'Terlambat sejak ${fmt.format(due)}'
                  : 'Jatuh tempo ${fmt.format(due)}',
              style: text.bodySmall?.copyWith(
                color: overdue ? AppColors.expense : null,
                fontWeight: overdue ? FontWeight.w600 : null,
              ),
            ),
        ],
      ),
      trailing: debt.isSettled
          ? const Icon(Icons.check_circle, color: Colors.green)
          : Text(
              CurrencyFormatter.format(debt.remaining),
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
    );
  }
}