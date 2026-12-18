import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/utils/currency_formatter.dart';
import '../../domain/entities/debt.dart';
import '../providers/debt_providers.dart';

DateTime _today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

class DebtFormPage extends ConsumerStatefulWidget {
  const DebtFormPage({super.key});

  @override
  ConsumerState<DebtFormPage> createState() => _DebtFormPageState();
}

class _DebtFormPageState extends ConsumerState<DebtFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _person = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  late DebtDirection _direction = ref.read(debtDirectionProvider);
  late DateTime _date = _today();
  DateTime? _due;

  @override
  void dispose() {
    _person.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool due}) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: due ? (_due ?? _date) : _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null) return;
    setState(() {
      if (due) {
        _due = picked;
      } else {
        _date = picked;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final due = _due;
    if (due != null && due.isBefore(_date)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jatuh tempo tidak boleh sebelum tanggal utang.')),
      );
      return;
    }
    final debt = Debt(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      person: _person.text.trim(),
      direction: _direction,
      amount: CurrencyFormatter.parse(_amount.text)!,
      date: _date,
      note: _note.text.trim(),
      dueDate: due,
    );
    ref.read(debtsProvider.notifier).add(debt);
    ref.read(debtDirectionProvider.notifier).set(_direction);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('EEEE, d MMMM y', 'id_ID');
    final isBorrowed = _direction == DebtDirection.borrowed;
    return Scaffold(
      appBar: AppBar(title: const Text('Catat utang')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            SegmentedButton<DebtDirection>(
              segments: const [
                ButtonSegment(value: DebtDirection.borrowed, label: Text('Utang saya'), icon: Icon(Icons.arrow_upward)),
                ButtonSegment(value: DebtDirection.lent, label: Text('Piutang'), icon: Icon(Icons.arrow_downward)),
              ],
              selected: {_direction},
              onSelectionChanged: (s) => setState(() => _direction = s.first),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _person,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: isBorrowed ? 'Saya berutang kepada' : 'Orang yang berutang ke saya',
                border: const OutlineInputBorder(),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Isi nama orangnya' : null,
            ),
            const SizedBox(height: 16),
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
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Catatan (opsional)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today),
              title: Text(fmt.format(_date)),
              subtitle: const Text('Tanggal utang'),
              onTap: () => _pickDate(due: false),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_busy),
              title: Text(_due == null ? 'Tanpa jatuh tempo' : fmt.format(_due!)),
              subtitle: const Text('Jatuh tempo (opsional)'),
              trailing: _due == null
                  ? null
                  : IconButton(
                      tooltip: 'Hapus jatuh tempo',
                      icon: const Icon(Icons.close),
                      onPressed: () => setState(() => _due = null),
                    ),
              onTap: () => _pickDate(due: true),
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