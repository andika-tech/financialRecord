import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/transaction_entry.dart';
import '../providers/budget_providers.dart';
import '../widgets/budget_progress_row.dart';
import '../widgets/cycle_selector.dart';

class BudgetPage extends ConsumerWidget {
  const BudgetPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final limits = ref.watch(budgetsProvider);
    final statuses = {
      for (final s in ref.watch(budgetStatusesProvider).valueOrNull ?? []) s.category: s,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Anggaran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const CycleSelector(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'Batas berlaku per siklus gajian. Ketuk kategori untuk mengatur.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          for (final c in AppCategories.forType(TransactionType.expense))
            InkWell(
              onTap: () => _editLimit(context, ref, c.name, limits[c.name]),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(c.icon),
                    const SizedBox(width: 16),
                    Expanded(
                      child: statuses[c.name] != null
                          ? BudgetProgressRow(status: statuses[c.name]!)
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: Theme.of(context).textTheme.bodyLarge),
                                Text(
                                  limits[c.name] != null
                                      ? 'Batas ${CurrencyFormatter.format(limits[c.name]!)}'
                                      : 'Belum diatur',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _editLimit(
    BuildContext context,
    WidgetRef ref,
    String category,
    int? current,
  ) async {
    final controller = TextEditingController(
      text: current == null ? '' : CurrencyFormatter.plain(current),
    );
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Anggaran $category'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
            ThousandsInputFormatter(),
          ],
          decoration: const InputDecoration(
            labelText: 'Batas per siklus',
            prefixText: 'Rp ',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          if (current != null)
            TextButton(onPressed: () => Navigator.pop(ctx, 0), child: const Text('Hapus')),
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, CurrencyFormatter.parse(controller.text) ?? 0),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null) {
      ref.read(budgetsProvider.notifier).setLimit(category, result);
    }
  }
}