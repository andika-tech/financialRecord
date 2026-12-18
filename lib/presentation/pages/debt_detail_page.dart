import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/debt.dart';
import '../providers/debt_providers.dart';

class DebtDetailPage extends ConsumerWidget {
  const DebtDetailPage({super.key, required this.debtId});

  final String debtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debt = ref.watch(debtsProvider).where((d) => d.id == debtId).firstOrNull;
    if (debt == null) return const Scaffold(body: SizedBox.shrink());

    final isBorrowed = debt.direction == DebtDirection.borrowed;
    final color = isBorrowed ? AppColors.expense : AppColors.income;
    final fmt = DateFormat('d MMM y', 'id_ID');
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(debt.person),
        actions: [
          IconButton(
            tooltip: 'Hapus',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref, debt),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isBorrowed
                        ? 'Saya berutang kepada ${debt.person}'
                        : '${debt.person} berutang ke saya',
                    style: text.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyFormatter.format(debt.remaining),
                    style: text.headlineMedium?.copyWith(
                      color: debt.isSettled ? null : color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    debt.isSettled
                        ? 'Lunas'
                        : 'sisa dari ${CurrencyFormatter.format(debt.amount)}',
                    style: text.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  LinearProgressIndicator(
                    value: debt.progress,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
          if (!debt.isSettled) ...[
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => _addPayment(context, ref, debt),
              icon: const Icon(Icons.add),
              label: Text(isBorrowed ? 'Catat pembayaran' : 'Catat penerimaan'),
            ),
          ],
          const SizedBox(height: 8),
          _InfoRow('Tanggal', fmt.format(debt.date)),
          _InfoRow('Jatuh tempo', debt.dueDate == null ? '-' : fmt.format(debt.dueDate!)),
          if (debt.note.isNotEmpty) _InfoRow('Catatan', debt.note),
          const Divider(height: 32),
          Text('Riwayat pembayaran', style: text.titleMedium),
          const SizedBox(height: 8),
          if (debt.payments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Belum ada pembayaran.'),
            )
          else
            for (final p in debt.payments.reversed)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.payments_outlined),
                title: Text(CurrencyFormatter.format(p.amount)),
                subtitle: Text(fmt.format(p.date)),
              ),
        ],
      ),
    );
  }

  Future<void> _addPayment(BuildContext context, WidgetRef ref, Debt debt) async {
    final controller = TextEditingController(text: CurrencyFormatter.plain(debt.remaining));
    final isBorrowed = debt.direction == DebtDirection.borrowed;
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isBorrowed ? 'Catat pembayaran' : 'Catat penerimaan'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(12),
            ThousandsInputFormatter(),
          ],
          decoration: InputDecoration(
            labelText: 'Jumlah',
            prefixText: 'Rp ',
            helperText: 'Maksimal ${CurrencyFormatter.format(debt.remaining)}',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, CurrencyFormatter.parse(controller.text) ?? 0),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result != null && result > 0) {
      final n = DateTime.now();
      ref
          .read(debtsProvider.notifier)
          .addPayment(debt.id, result, DateTime(n.year, n.month, n.day));
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Debt debt) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus catatan utang?'),
        content: Text('${debt.person} • ${CurrencyFormatter.format(debt.amount)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      final notifier = ref.read(debtsProvider.notifier);
      Navigator.pop(context);
      notifier.remove(debt.id);
    }
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: Theme.of(context).textTheme.bodySmall),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}