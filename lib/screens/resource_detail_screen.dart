import 'package:flutter/material.dart';

import '../models/budget.dart';
import '../models/expense.dart';
import '../models/packing_item.dart';
import '../services/budget_service.dart';
import '../services/expense_service.dart';
import '../services/packing_list_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'resource_form_screen.dart';
import 'travel_resource.dart';

class ResourceDetailScreen extends StatefulWidget {
  const ResourceDetailScreen({
    super.key,
    required this.resource,
    required this.id,
  });

  final TravelResource resource;
  final int id;

  @override
  State<ResourceDetailScreen> createState() => _ResourceDetailScreenState();
}

class _ResourceDetailScreenState extends State<ResourceDetailScreen> {
  Object? _item;
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(showLoader: false);
  }

  Future<void> _load({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }
    try {
      final Object item = switch (widget.resource) {
        TravelResource.expenses => await ExpenseService.getExpense(widget.id),
        TravelResource.packingLists =>
          await PackingListService.getPackingList(widget.id),
        TravelResource.budgets => await BudgetService.getBudget(widget.id),
      };
      if (!mounted) return;
      setState(() {
        _item = item;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = errorMessageFrom(
          error,
          'Gagal memuat detail ${widget.resource.label.toLowerCase()}.',
        );
      });
    }
  }

  Future<void> _openEdit() async {
    final Object? current = _item;
    if (current == null || _isDeleting) return;
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => ResourceFormScreen(
          resource: widget.resource,
          initialItem: current,
        ),
      ),
    );
    if (mounted && updated == true) await _load();
  }

  Future<void> _confirmDelete() async {
    final Object? current = _item;
    if (current == null || _isDeleting) return;
    final String title = _itemTitle(current);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
        title: Text('Hapus ${widget.resource.label.toLowerCase()}?'),
        content: Text('"$title" akan dihapus permanen.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: AppColors.surface,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _isDeleting = true);
    try {
      switch (widget.resource) {
        case TravelResource.expenses:
          await ExpenseService.deleteExpense(widget.id);
        case TravelResource.packingLists:
          await PackingListService.deletePackingList(widget.id);
        case TravelResource.budgets:
          await BudgetService.deleteBudget(widget.id);
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        '${widget.resource.label} berhasil dihapus.',
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      setState(() => _isDeleting = false);
      showAppSnackBar(
        context,
        errorMessageFrom(
          error,
          'Gagal menghapus ${widget.resource.label.toLowerCase()}.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detail ${widget.resource.label}')),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat detail...')
            : _error != null
            ? AppErrorView(message: _error!, onRetry: _load)
            : _buildContent(context, _item!),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Object item) {
    final List<(String, String)> details = switch (item) {
      Expense value => <(String, String)>[
        ('Kategori', value.category),
        ('Jumlah', formatRupiah(value.amount)),
        ('Tanggal', value.date),
      ],
      PackingItem value => <(String, String)>[
        ('Jumlah', value.quantity.toString()),
        ('Status', value.isPacked ? 'Sudah disiapkan' : 'Belum disiapkan'),
      ],
      Budget value => <(String, String)>[
        ('Kategori', value.category),
        ('Batas pengeluaran', formatRupiah(value.limitAmount)),
      ],
      _ => <(String, String)>[],
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: <Widget>[
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          color: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.primarySoft,
                  foregroundColor: AppColors.primaryDark,
                  child: Icon(widget.resource.icon, size: 28),
                ),
                const SizedBox(height: 16),
                Text(
                  _itemTitle(item),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                for (final (String, String) detail in details)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            detail.$1,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        Text(
                          detail.$2,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _isDeleting ? null : _openEdit,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Ubah'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _isDeleting ? null : _confirmDelete,
          icon: _isDeleting
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.error,
                  ),
                )
              : const Icon(Icons.delete_outline_rounded),
          label: Text(_isDeleting ? 'Menghapus...' : 'Hapus'),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
        ),
      ],
    );
  }
}

String _itemTitle(Object item) => switch (item) {
  Expense value => value.title,
  PackingItem value => value.itemName,
  Budget value => value.title,
  _ => '',
};
