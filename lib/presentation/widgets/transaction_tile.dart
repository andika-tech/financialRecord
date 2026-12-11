import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/constants/app_categories.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/transaction_entry.dart';
import '../pages/transaction_form_page.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.entry});

  final TransactionEntry entry;

  @override
  Widget build(BuildContext context) {
    final color = entry.isIncome ? AppColors.income : AppColors.expense;
    final sign = entry.isIncome ? '+' : '-';
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TransactionFormPage(existing: entry)),
      ),
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(AppCategories.iconOf(entry.type, entry.category), color: color),
      ),
      title: Text(entry.title),
      subtitle: Text('${entry.category} • ${DateFormat('d MMM y', 'id_ID').format(entry.date)}'),
      trailing: Text(
        '$sign${CurrencyFormatter.format(entry.amount)}',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
