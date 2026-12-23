import 'package:flutter/material.dart';

enum TravelResource { expenses, packingLists, budgets }

extension TravelResourcePresentation on TravelResource {
  String get label => switch (this) {
    TravelResource.expenses => 'Pengeluaran',
    TravelResource.packingLists => 'Packing list',
    TravelResource.budgets => 'Budget',
  };

  String get addLabel => switch (this) {
    TravelResource.expenses => 'Tambah pengeluaran',
    TravelResource.packingLists => 'Tambah item',
    TravelResource.budgets => 'Tambah budget',
  };

  IconData get icon => switch (this) {
    TravelResource.expenses => Icons.receipt_long_outlined,
    TravelResource.packingLists => Icons.luggage_outlined,
    TravelResource.budgets => Icons.account_balance_wallet_outlined,
  };

  String get emptyMessage => switch (this) {
    TravelResource.expenses => 'Catat pengeluaran perjalanan pertamamu.',
    TravelResource.packingLists => 'Tambahkan barang yang perlu disiapkan.',
    TravelResource.budgets => 'Buat batas pengeluaran untuk perjalananmu.',
  };
}
