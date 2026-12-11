import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../pages/budget_page.dart';
import '../providers/budget_providers.dart';
import 'budget_progress_row.dart';

/// Ringkasan anggaran di Beranda: 3 anggaran yang paling mendekati batas.
class BudgetCard extends ConsumerWidget {
  const BudgetCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statuses = ref.watch(budgetStatusesProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Anggaran', style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const BudgetPage()),
                  ),
                  child: const Text('Atur'),
                ),
              ],
            ),
            statuses.when(
              loading: () => const SizedBox(height: 24),
              error: (e, _) => const Text('Gagal memuat anggaran'),
              data: (list) {
                if (list.isEmpty) {
                  return const Text(
                    'Belum ada anggaran. Atur batas per kategori supaya pengeluaran lebih terkontrol.',
                  );
                }
                return Column(
                  children: [for (final s in list.take(3)) BudgetProgressRow(status: s)],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}