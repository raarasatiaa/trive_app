import 'package:flutter/material.dart';

import '../models/travel_tip.dart';
import '../services/travel_tip_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'travel_tip_form_screen.dart';

/// Halaman detail tips perjalanan dengan aksi ubah dan hapus.
class TravelTipDetailScreen extends StatefulWidget {
  const TravelTipDetailScreen({super.key, required this.tipId});

  final int tipId;

  @override
  State<TravelTipDetailScreen> createState() => _TravelTipDetailScreenState();
}

class _TravelTipDetailScreenState extends State<TravelTipDetailScreen> {
  TravelTip? _tip;
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadTip(showLoader: false);
  }

  Future<void> _loadTip({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final TravelTip tip = await TravelTipService.getTravelTip(widget.tipId);
      if (!mounted) {
        return;
      }
      setState(() {
        _tip = tip;
        _isLoading = false;
        _error = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoading = false;
        _error = errorMessageFrom(
          error,
          'Gagal memuat detail tips perjalanan. Silakan coba lagi.',
        );
      });
    }
  }

  Future<void> _openEdit() async {
    final TravelTip? current = _tip;
    if (current == null || _isDeleting) {
      return;
    }
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => TravelTipFormScreen(tip: current),
      ),
    );
    if (!mounted || updated != true) {
      return;
    }
    await _loadTip();
  }

  Future<void> _confirmDelete() async {
    final TravelTip? current = _tip;
    if (current == null || _isDeleting) {
      return;
    }
    final String title = current.title.trim().isEmpty
        ? 'Tips ini'
        : '"${current.title}"';

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          title: const Text('Hapus tips perjalanan?'),
          content: Text('$title akan dihapus permanen.'),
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
                minimumSize: const Size(88, 44),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      await TravelTipService.deleteTravelTip(current.id);
      if (!mounted) {
        return;
      }
      showAppSnackBar(context, 'Tips perjalanan berhasil dihapus.');
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isDeleting = false;
      });
      showAppSnackBar(
        context,
        errorMessageFrom(
          error,
          'Gagal menghapus tips perjalanan. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Travel Tips')),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat detail tips...')
            : _error != null
            ? AppErrorView(message: _error!, onRetry: _loadTip)
            : _buildContent(context, _tip!),
      ),
    );
  }

  Widget _buildContent(BuildContext context, TravelTip tip) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String title = tip.title.trim().isEmpty ? 'Tanpa judul' : tip.title;
    final String category = tip.category.trim().isEmpty
        ? 'Umum'
        : tip.category;
    final String content = tip.content.trim().isEmpty
        ? 'Belum ada isi tips'
        : tip.content;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 34,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        category,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.primaryDark,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Isi tips',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      content,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isDeleting ? null : _openEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
                label: const Text('Ubah tips'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isDeleting ? null : _confirmDelete,
                icon: _isDeleting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: AppColors.error,
                        ),
                      )
                    : const Icon(Icons.delete_outline_rounded, size: 20),
                label: Text(_isDeleting ? 'Menghapus...' : 'Hapus tips'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: BorderSide(
                    color: AppColors.error.withValues(alpha: 0.4),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
