import 'package:flutter/material.dart';

import '../models/travel_tip.dart';
import '../services/travel_tip_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'travel_tip_detail_screen.dart';
import 'travel_tip_form_screen.dart';

/// Halaman daftar tips perjalanan.
class TravelTipListScreen extends StatefulWidget {
  const TravelTipListScreen({super.key});

  @override
  State<TravelTipListScreen> createState() => _TravelTipListScreenState();
}

class _TravelTipListScreenState extends State<TravelTipListScreen> {
  List<TravelTip> _tips = <TravelTip>[];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTips(showLoader: false);
  }

  Future<void> _loadTips({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final List<TravelTip> tips = await TravelTipService.getTravelTips();
      if (!mounted) {
        return;
      }
      setState(() {
        _tips = tips;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      final String message = errorMessageFrom(
        error,
        'Gagal memuat tips perjalanan. Silakan coba lagi.',
      );
      if (!showLoader && _tips.isNotEmpty) {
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
        builder: (BuildContext context) => const TravelTipFormScreen(),
      ),
    );
    if (!mounted) {
      return;
    }
    if (created == true) {
      await _loadTips(showLoader: false);
    }
  }

  Future<void> _openDetail(TravelTip tip) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => TravelTipDetailScreen(tipId: tip.id),
      ),
    );
    if (!mounted) {
      return;
    }
    await _loadTips(showLoader: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Travel Tips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.surface,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Tambah tips'),
      ),
      body: SafeArea(top: false, child: _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const AppLoadingView(message: 'Memuat tips perjalanan...');
    }
    if (_error != null) {
      return AppErrorView(message: _error!, onRetry: _loadTips);
    }
    if (_tips.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _loadTips(showLoader: false),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(24, 48, 24, 110),
          children: const <Widget>[
            AppEmptyView(
              icon: Icons.lightbulb_outline_rounded,
              title: 'Belum ada tips',
              message: 'Tambahkan tips perjalanan agar wisatawan lain terbantu.',
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _loadTips(showLoader: false),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
        itemCount: _tips.length,
        itemBuilder: (BuildContext context, int index) {
          final TravelTip tip = _tips[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _TravelTipCard(tip: tip, onTap: () => _openDetail(tip)),
          );
        },
      ),
    );
  }
}

class _TravelTipCard extends StatelessWidget {
  const _TravelTipCard({required this.tip, required this.onTap});

  final TravelTip tip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String title = tip.title.trim().isEmpty ? 'Tanpa judul' : tip.title;
    final String category = tip.category.trim().isEmpty
        ? 'Umum'
        : tip.category;
    final String content = tip.content.trim().isEmpty
        ? 'Belum ada isi tips'
        : tip.content;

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
                  Icons.lightbulb_outline_rounded,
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
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      category,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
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
