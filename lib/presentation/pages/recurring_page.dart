import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/entities/transaction_entry.dart';
import '../providers/recurring_providers.dart';
import 'recurring_form_page.dart';

class RecurringPage extends ConsumerWidget {
  const RecurringPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rules = ref.watch(recurringProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi berulang')),
      body: rules.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Belum ada transaksi berulang.\nContoh: gaji tiap tanggal gajian, cicilan, atau langganan.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.only(bottom: 96),
              children: [for (final r in rules) _RuleTile(rule: r)],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const RecurringFormPage()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}

class _RuleTile extends ConsumerWidget {
  const _RuleTile({required this.rule});

  final RecurringRule rule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = rule.type == TransactionType.income ? AppColors.income : AppColors.expense;
    final schedule = rule.followsPayday ? 'Tiap tanggal gajian' : 'Tiap tanggal ${rule.dayOfMonth}';
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.15),
        child: Icon(AppCategories.iconOf(rule.type, rule.category), color: color),
      ),
      title: Text(rule.title),
      subtitle: Text('${rule.category} • $schedule'),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            CurrencyFormatter.format(rule.amount),
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus transaksi berulang?'),
        content: const Text('Transaksi yang sudah tercatat tidak ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) ref.read(recurringProvider.notifier).remove(rule.id);
  }
}