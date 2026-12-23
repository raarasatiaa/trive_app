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
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
        itemCount: _items.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          final Object item = _items[index];
          return Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: AppColors.surface,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: AppColors.border),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              leading: CircleAvatar(
                backgroundColor: AppColors.primarySoft,
                foregroundColor: AppColors.primaryDark,
                child: Icon(widget.resource.icon),
              ),
              title: Text(
                _itemTitle(item),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(_itemSubtitle(item)),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => _openDetail(item),
            ),
          );
        },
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
