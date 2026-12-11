import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../providers/providers.dart';

/// Panah kiri/kanan untuk berpindah antar siklus gajian.
class CycleSelector extends ConsumerWidget {
  const CycleSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cycle = ref.watch(selectedCycleProvider);
    final offset = ref.watch(cycleOffsetProvider);
    final notifier = ref.read(cycleOffsetProvider.notifier);
    final fmt = DateFormat('d MMM y', 'id_ID');
    final lastDay = DateTime(cycle.end.year, cycle.end.month, cycle.end.day - 1);
    final text = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: 'Siklus sebelumnya',
          icon: const Icon(Icons.chevron_left),
          onPressed: notifier.previous,
        ),
        Column(
          children: [
            Text('${fmt.format(cycle.start)} – ${fmt.format(lastDay)}', style: text.titleSmall),
            if (offset == 0) Text('Siklus saat ini', style: text.bodySmall),
          ],
        ),
        IconButton(
          tooltip: 'Siklus berikutnya',
          icon: const Icon(Icons.chevron_right),
          onPressed: offset < 0 ? notifier.next : null,
        ),
      ],
    );
  }
}