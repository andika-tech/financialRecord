import 'package:flutter/material.dart';

import '../../domain/entities/transaction_entry.dart';

class AppCategory {
  const AppCategory(this.name, this.icon);
  final String name;
  final IconData icon;
}

class AppCategories {
  const AppCategories._();

  static const income = [
    AppCategory('Gaji', Icons.payments),
    AppCategory('Bonus', Icons.card_giftcard),
    AppCategory('Lainnya', Icons.add_circle_outline),
  ];

  static const expense = [
    AppCategory('Makan', Icons.restaurant),
    AppCategory('Transport', Icons.directions_bus),
    AppCategory('Tagihan', Icons.receipt_long),
    AppCategory('Belanja', Icons.shopping_bag),
    AppCategory('Hiburan', Icons.movie),
    AppCategory('Kesehatan', Icons.local_hospital),
    AppCategory('Lainnya', Icons.more_horiz),
  ];

  static List<AppCategory> forType(TransactionType type) =>
      type == TransactionType.income ? income : expense;

  static IconData iconOf(TransactionType type, String name) => forType(type)
      .firstWhere((c) => c.name == name, orElse: () => forType(type).last)
      .icon;
}
