import 'package:flutter/material.dart';

import '../models/bucket_list.dart';
import '../services/bucket_list_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'bucket_list_form_screen.dart';

/// Halaman detail bucket list dengan aksi ubah dan hapus.
class BucketListDetailScreen extends StatefulWidget {
  const BucketListDetailScreen({super.key, required this.bucketListId});

  final int bucketListId;

  @override
  State<BucketListDetailScreen> createState() => _BucketListDetailScreenState();
}

class _BucketListDetailScreenState extends State<BucketListDetailScreen> {
  BucketList? _item;
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadItem(showLoader: false);
  }

  Future<void> _loadItem({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final BucketList item = await BucketListService.getBucketList(
        widget.bucketListId,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _item = item;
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
          'Gagal memuat detail bucket list. Silakan coba lagi.',
        );
      });
    }
  }

  Future<void> _openEdit() async {
    final BucketList? current = _item;
    if (current == null || _isDeleting) {
      return;
    }
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) =>
            BucketListFormScreen(bucketList: current),
      ),
    );
    if (!mounted || updated != true) {
      return;
    }
    await _loadItem();
  }

  Future<void> _confirmDelete() async {
    final BucketList? current = _item;
    if (current == null || _isDeleting) {
      return;
    }
    final String name = current.placeName.trim().isEmpty
        ? 'Tempat ini'
        : '"${current.placeName}"';

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          title: const Text('Hapus bucket list?'),
          content: Text('$name akan dihapus permanen dari bucket list.'),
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
      await BucketListService.deleteBucketList(current.id);
      if (!mounted) {
        return;
      }
      showAppSnackBar(context, 'Bucket list berhasil dihapus.');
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
          'Gagal menghapus bucket list. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Bucket List')),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat detail bucket list...')
            : _error != null
            ? AppErrorView(message: _error!, onRetry: _loadItem)
            : _buildContent(context, _item!),
      ),
    );
  }

  Widget _buildContent(BuildContext context, BucketList item) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String name = item.placeName.trim().isEmpty
        ? 'Tempat tanpa nama'
        : item.placeName;
    final String targetDate = item.targetDate.trim().isEmpty
        ? 'Tanggal belum ditentukan'
        : item.targetDate;
    final String notes = item.notes.trim().isEmpty
        ? 'Tidak ada catatan'
        : item.notes;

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
                        Icons.flag_outlined,
                        size: 34,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      name,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(label: 'Target tanggal', value: targetDate),
                    const SizedBox(height: 12),
                    Text(
                      'Catatan',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notes,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isDeleting ? null : _openEdit,
                icon: const Icon(Icons.edit_outlined, size: 20),
                label: const Text('Ubah bucket list'),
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
                label: Text(
                  _isDeleting ? 'Menghapus...' : 'Hapus bucket list',
                ),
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

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Row(
      children: <Widget>[
        const Icon(
          Icons.event_outlined,
          size: 20,
          color: AppColors.primaryDark,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
