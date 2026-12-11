import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../domain/logic/csv_exporter.dart';
import '../providers/providers.dart';

/// Membuat file CSV dari semua transaksi lalu membuka menu bagikan.
Future<void> exportCsv(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final items = ref.read(transactionsProvider).valueOrNull ?? [];
  if (items.isEmpty) {
    messenger.showSnackBar(const SnackBar(content: Text('Belum ada transaksi untuk diekspor.')));
    return;
  }
  try {
    // Titik koma + BOM supaya terbuka rapi di Excel (regional Indonesia).
    final csv = '\uFEFF${CsvExporter.build(items, delimiter: ';')}';
    final dir = await getTemporaryDirectory();
    final n = DateTime.now();
    final stamp =
        '${n.year}${n.month.toString().padLeft(2, '0')}${n.day.toString().padLeft(2, '0')}';
    final file = File('${dir.path}/catat_duit_$stamp.csv');
    await file.writeAsString(csv);
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'text/csv')],
      subject: 'Catat Duit - ekspor transaksi',
    );
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text('Gagal mengekspor: $e')));
  }
}