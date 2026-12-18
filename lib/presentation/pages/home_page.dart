import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/transaction_entry.dart';
import '../actions/export_csv_action.dart';
import '../providers/providers.dart';
import '../providers/recurring_providers.dart';
import '../widgets/budget_card.dart';
import '../widgets/cycle_selector.dart';
import '../widgets/summary_card.dart';
import '../widgets/transaction_tile.dart';
import 'debt_form_page.dart';
import 'debts_tab.dart';
import 'recurring_page.dart';
import 'stats_tab.dart';
import 'transaction_form_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  static const _titles = ['Catat Duit', 'Riwayat', 'Statistik', 'Utang'];
  static const _debtTab = 3;
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    // Catat transaksi berulang yang sudah jatuh tempo.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(recurringProvider.notifier).processDue();
    });
  }

  @override
  Widget build(BuildContext context) {
    final onDebtTab = _tab == _debtTab;
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          IconButton(
            tooltip: 'Transaksi berulang',
            icon: const Icon(Icons.autorenew),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RecurringPage()),
            ),
          ),
          IconButton(
            tooltip: 'Ekspor CSV',
            icon: const Icon(Icons.file_download_outlined),
            onPressed: () => exportCsv(context, ref),
          ),
          IconButton(
            tooltip: 'Tanggal gajian',
            icon: const Icon(Icons.event_repeat),
            onPressed: () => _showPaydayDialog(context),
          ),
        ],
      ),
      body: IndexedStack(
        index: _tab,
        children: const [_DashboardTab(), _HistoryTab(), StatsTab(), DebtsTab()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => onDebtTab ? const DebtFormPage() : const TransactionFormPage(),
          ),
        ),
        icon: const Icon(Icons.add),
        label: Text(onDebtTab ? 'Tambah utang' : 'Catat'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.pie_chart_outline), selectedIcon: Icon(Icons.pie_chart), label: 'Statistik'),
          NavigationDestination(icon: Icon(Icons.people_alt_outlined), selectedIcon: Icon(Icons.people_alt), label: 'Utang'),
        ],
      ),
    );
  }

  Future<void> _showPaydayDialog(BuildContext context) {
    var selected = ref.read(paydayProvider);
    return showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tanggal gajian'),
          content: DropdownButton<int>(
            value: selected,
            isExpanded: true,
            items: [for (var d = 1; d <= 31; d++) DropdownMenuItem(value: d, child: Text('Tanggal $d'))],
            onChanged: (v) => setLocal(() => selected = v ?? selected),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                ref.read(paydayProvider.notifier).set(selected);
                Navigator.pop(ctx);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardTab extends ConsumerWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(overviewProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat data: $e')),
          data: (o) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              const CycleSelector(),
              const SizedBox(height: 8),
              SummaryCard(overview: o),
              const SizedBox(height: 16),
              const BudgetCard(),
              const SizedBox(height: 24),
              Text('Transaksi di siklus ini', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              if (o.cycleRecent.isEmpty)
                const _EmptyState()
              else
                for (final t in o.cycleRecent) TransactionTile(entry: t),
            ],
          ),
        );
  }
}

class _HistoryTab extends ConsumerWidget {
  const _HistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref.watch(transactionsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Gagal memuat data: $e')),
          data: (list) {
            if (list.isEmpty) return const _EmptyState();
            final fmt = DateFormat('EEEE, d MMMM y', 'id_ID');
            final children = <Widget>[];
            DateTime? lastDay;
            for (final t in list) {
              final day = DateTime(t.date.year, t.date.month, t.date.day);
              if (lastDay != day) {
                children.add(Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(fmt.format(day), style: Theme.of(context).textTheme.labelLarge),
                ));
                lastDay = day;
              }
              children.add(_DismissibleTile(entry: t));
            }
            return ListView(padding: const EdgeInsets.only(bottom: 96), children: children);
          },
        );
  }
}

class _DismissibleTile extends ConsumerWidget {
  const _DismissibleTile({required this.entry});

  final TransactionEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Dismissible(
      key: ValueKey(entry.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Theme.of(context).colorScheme.errorContainer,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        child: const Icon(Icons.delete),
      ),
      confirmDismiss: (_) async =>
          await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Hapus transaksi?'),
              content: Text(entry.title),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
                FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hapus')),
              ],
            ),
          ) ??
          false,
      onDismissed: (_) => ref.read(transactionsProvider.notifier).delete(entry.id!),
      child: TransactionTile(entry: entry),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(32),
      child: Center(child: Text('Belum ada transaksi.\nKetuk "Catat" untuk mulai.', textAlign: TextAlign.center)),
    );
  }
}