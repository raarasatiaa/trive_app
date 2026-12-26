import 'package:flutter/material.dart';

import '../models/bucket_list.dart';
import '../services/bucket_list_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'bucket_list_detail_screen.dart';
import 'bucket_list_form_screen.dart';

/// Halaman daftar bucket list.
class BucketListListScreen extends StatefulWidget {
  const BucketListListScreen({super.key});

  @override
  State<BucketListListScreen> createState() => _BucketListListScreenState();
}

class _BucketListListScreenState extends State<BucketListListScreen> {
  List<BucketList> _items = <BucketList>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItems(showLoader: false);
  }

  Future<void> _loadItems({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final List<BucketList> items = await BucketListService.getBucketLists();
      if (!mounted) {
        return;
      }
      setState(() {
        _items = items;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      final String message = errorMessageFrom(
        error,
        'Gagal memuat bucket list. Silakan coba lagi.',
      );
      if (!showLoader && _items.isNotEmpty) {
        setState(() {
          _isLoading = false;
        });
        showAppSnackBar(context, message, isError: true);
      } else {
        setState(() {
          _isLoading = false;
          _error = message;
        });
      }
    }
  }

  Future<void> _openCreate() async {
    final bool? created = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => const BucketListFormScreen(),
      ),
    );
    if (!mounted) {
      return;
    }
    if (created == true) {
      await _loadItems(showLoader: false);
    }
  }

  Future<void> _openDetail(BucketList item) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) =>
            BucketListDetailScreen(bucketListId: item.id),
      ),
    );
    if (!mounted) {
      return;
    }
    await _loadItems(showLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bucket List')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah tempat'),
      ),
      body: SafeArea(top: false, child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingView(message: 'Memuat bucket list...');
    }
    if (_error != null) {
      return AppErrorView(message: _error!, onRetry: _loadItems);
    }
    if (_items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadItems(showLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 110),
          children: const <Widget>[
            AppEmptyView(
              icon: Icons.flag_outlined,
              title: 'Bucket list masih kosong',
              message: 'Tambahkan tempat yang ingin kamu kunjungi.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadItems(showLoader: false),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
        itemCount: _items.length,
        itemBuilder: (BuildContext context, int index) {
          final BucketList item = _items[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _BucketListCard(
              item: item,
              onTap: () => _openDetail(item),
            ),
          );
        },
      ),
    );
  }
}

class _BucketListCard extends StatelessWidget {
  const _BucketListCard({required this.item, required this.onTap});

  final BucketList item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String name = item.placeName.trim().isEmpty
        ? 'Tempat tanpa nama'
        : item.placeName;
    final String targetDate = item.targetDate.trim().isEmpty
        ? 'Tanggal belum ditentukan'
        : item.targetDate;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.flag_outlined,
                  size: 22,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.event_outlined,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            targetDate,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
