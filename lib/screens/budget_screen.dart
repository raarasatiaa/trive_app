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
import 'resource_detail_screen.dart';
import 'resource_form_screen.dart';
import 'travel_resource.dart';

/// Pengeluaran, packing list, dan budget dalam satu layar bertab.
class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  TravelResource _selectedResource = TravelResource.expenses;
  int _refreshVersion = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: TravelResource.values.length, vsync: this)
      ..addListener(_updateSelectedResource);
  }

  void _updateSelectedResource() {
    if (_tabController.indexIsChanging) return;
    setState(() {
      _selectedResource = TravelResource.values[_tabController.index];
    });
  }

  @override
  void dispose() {
    _tabController
      ..removeListener(_updateSelectedResource)
      ..dispose();
    super.dispose();
  }

  Future<void> _openCreate() async {
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            ResourceFormScreen(resource: _selectedResource),
      ),
    );
    if (created == true && mounted) {
      setState(() => _refreshVersion++);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Persiapan & Pengeluaran'),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          tabs: TravelResource.values
              .map((TravelResource resource) => Tab(text: resource.label))
              .toList(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        icon: const Icon(Icons.add_rounded),
        label: Text(_selectedResource.addLabel),
      ),
      body: SafeArea(
        top: false,
        child: TabBarView(
          controller: _tabController,
          children: TravelResource.values
              .map<Widget>(
                (TravelResource resource) => _ResourceList(
                  key: ValueKey<String>(
                    '${resource.name}-${resource == _selectedResource ? _refreshVersion : 0}',
                  ),
                  resource: resource,
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _ResourceList extends StatefulWidget {
  const _ResourceList({super.key, required this.resource});

  final TravelResource resource;

  @override
  State<_ResourceList> createState() => _ResourceListState();
}

class _ResourceListState extends State<_ResourceList>
    with AutomaticKeepAliveClientMixin {
  List<Object> _items = <Object>[];
  bool _isLoading = true;
  String? _error;

  @override
  bool get wantKeepAlive => true;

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
      final List<Object> items = switch (widget.resource) {
        TravelResource.expenses =>
          List<Object>.from(await ExpenseService.getExpenses()),
        TravelResource.packingLists =>
          List<Object>.from(await PackingListService.getPackingLists()),
        TravelResource.budgets =>
          List<Object>.from(await BudgetService.getBudgets()),
      };
      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      final String message = errorMessageFrom(
        error,
        'Gagal memuat ${widget.resource.label.toLowerCase()}.',
      );
      if (!showLoader && _items.isNotEmpty) {
        setState(() => _isLoading = false);
        showAppSnackBar(context, message, isError: true);
      } else {
        setState(() {
          _isLoading = false;
          _error = message;
        });
      }
    }
  }

  Future<void> _openDetail(Object item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ResourceDetailScreen(
          resource: widget.resource,
          id: _itemId(item),
        ),
      ),
    );
    if (mounted) await _load(showLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    if (_isLoading) {
      return AppLoadingView(
        message: 'Memuat ${widget.resource.label.toLowerCase()}...',
      );
    }
    if (_error != null) {
      return AppErrorView(message: _error!, onRetry: _load);
    }
    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _load(showLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 110),
          children: <Widget>[
            AppEmptyView(
              icon: widget.resource.icon,
              title: 'Belum ada ${widget.resource.label.toLowerCase()}',
              message: widget.resource.emptyMessage,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _load(showLoader: false),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 104),
        itemCount: _items.length + 1,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return _ResourceSummaryBanner(
              resource: widget.resource,
              items: _items,
            );
          }
          final Object item = _items[index - 1];
          final bool isPacked = item is PackingItem && item.isPacked;

          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 10,
              ),
              leading: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPacked
                      ? AppColors.successSoft
                      : AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isPacked ? Icons.check_circle_rounded : widget.resource.icon,
                  color: isPacked ? AppColors.success : AppColors.primaryDark,
                ),
              ),
              title: Text(
                _itemTitle(item),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  _itemSubtitle(item),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              trailing: const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
              onTap: () => _openDetail(item),
            ),
          );
        },
      ),
    );
  }
}

class _ResourceSummaryBanner extends StatelessWidget {
  const _ResourceSummaryBanner({required this.resource, required this.items});

  final TravelResource resource;
  final List<Object> items;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    String label = '';
    String value = '';
    double? progress;

    switch (resource) {
      case TravelResource.expenses:
        final num total = items.whereType<Expense>().fold<num>(
          0,
          (num sum, Expense e) => sum + e.amount,
        );
        label = 'Total pengeluaran (${items.length} catatan)';
        value = formatRupiah(total);
      case TravelResource.packingLists:
        final List<PackingItem> list = items.whereType<PackingItem>().toList();
        final int packed = list.where((PackingItem i) => i.isPacked).length;
        label = 'Progress packing list';
        value = '$packed dari ${list.length} item siap';
        progress = list.isEmpty ? 0 : packed / list.length;
      case TravelResource.budgets:
        final num total = items.whereType<Budget>().fold<num>(
          0,
          (num sum, Budget b) => sum + b.limitAmount,
        );
        label = 'Total anggaran (${items.length} pos)';
        value = formatRupiah(total);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.surface.withValues(alpha: 0.88),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: textTheme.titleLarge?.copyWith(
              color: AppColors.surface,
              fontWeight: FontWeight.w800,
            ),
          ),
          if (progress != null) ...<Widget>[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: AppColors.surface.withValues(alpha: 0.25),
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.surface,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

int _itemId(Object item) => switch (item) {
  Expense value => value.id,
  PackingItem value => value.id,
  Budget value => value.id,
  _ => throw StateError('Jenis data perjalanan tidak dikenal.'),
};

String _itemTitle(Object item) => switch (item) {
  Expense value => value.title,
  PackingItem value => value.itemName,
  Budget value => value.title,
  _ => '',
};

String _itemSubtitle(Object item) => switch (item) {
  Expense value =>
    '${value.category} · ${formatRupiah(value.amount)} · ${value.date}',
  PackingItem value =>
    'Jumlah ${value.quantity} · ${value.isPacked ? 'Sudah disiapkan' : 'Belum disiapkan'}',
  Budget value =>
    '${value.category} · Batas ${formatRupiah(value.limitAmount)}',
  _ => '',
};
