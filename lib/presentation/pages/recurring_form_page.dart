import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_categories.dart';
import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/recurring_rule.dart';
import '../../domain/entities/transaction_entry.dart';
import '../providers/recurring_providers.dart';

class RecurringFormPage extends ConsumerStatefulWidget {
  const RecurringFormPage({super.key});

  @override
  ConsumerState<RecurringFormPage> createState() => _RecurringFormPageState();
}

class _RecurringFormPageState extends ConsumerState<RecurringFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  TransactionType _type = TransactionType.income;
  late String _category = AppCategories.forType(_type).first.name;
  int _day = 25;
  bool _followsPayday = true;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _title.text.trim();
    final now = DateTime.now();
    final rule = RecurringRule(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.isEmpty ? _category : title,
      amount: CurrencyFormatter.parse(_amount.text)!,
      type: _type,
      category: _category,
      dayOfMonth: _day,
      followsPayday: _followsPayday,
      startDate: DateTime(now.year, now.month, now.day),
    );
    await ref.read(recurringProvider.notifier).add(rule);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final categories = AppCategories.forType(_type);
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi berulang baru')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<TransactionType>(
              segments: const [
                ButtonSegment(value: TransactionType.income, label: Text('Pemasukan'), icon: Icon(Icons.arrow_downward)),
                ButtonSegment(value: TransactionType.expense, label: Text('Pengeluaran'), icon: Icon(Icons.arrow_upward)),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _category = AppCategories.forType(_type).first.name;
              }),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(12),
                ThousandsInputFormatter(),
              ],
              decoration: const InputDecoration(labelText: 'Jumlah', prefixText: 'Rp ', border: OutlineInputBorder()),
              validator: (v) {
                final n = CurrencyFormatter.parse(v ?? '');
                return (n == null || n <= 0) ? 'Masukkan jumlah yang valid' : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            Text('Kategori', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    avatar: Icon(c.icon, size: 18),
                    label: Text(c.name),
                    selected: _category == c.name,
                    onSelected: (_) => setState(() => _category = c.name),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Ikuti tanggal gajian'),
              value: _followsPayday,
              onChanged: (v) => setState(() => _followsPayday = v),
            ),
            if (!_followsPayday)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Tanggal setiap bulan'),
                trailing: DropdownButton<int>(
                  value: _day,
                  items: [for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text('$d'))],
                  onChanged: (v) => setState(() => _day = v ?? _day),
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Transaksi dicatat otomatis saat aplikasi dibuka pada atau setelah tanggalnya.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Padding(padding: EdgeInsets.all(12), child: Text('Simpan')),
            ),
          ],
        ),
      ),
    );
  }
}