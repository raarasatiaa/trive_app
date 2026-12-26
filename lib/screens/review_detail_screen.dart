import 'package:flutter/material.dart';

import '../models/review.dart';
import '../services/review_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import '../widgets/status_views.dart';
import 'review_form_screen.dart';

/// Halaman detail review dengan aksi ubah dan hapus.
class ReviewDetailScreen extends StatefulWidget {
  const ReviewDetailScreen({super.key, required this.reviewId});

  final int reviewId;

  @override
  State<ReviewDetailScreen> createState() => _ReviewDetailScreenState();
}

class _ReviewDetailScreenState extends State<ReviewDetailScreen> {
  Review? _review;
  bool _isLoading = true;
  bool _isDeleting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadReview(showLoader: false);
  }

  Future<void> _loadReview({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoading = true;
        _error = null;
      });
    }

    try {
      final Review review = await ReviewService.getReview(widget.reviewId);
      if (!mounted) {
        return;
      }
      setState(() {
        _review = review;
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
          'Gagal memuat detail review. Silakan coba lagi.',
        );
      });
    }
  }

  Future<void> _openEdit() async {
    final Review? current = _review;
    if (current == null || _isDeleting) {
      return;
    }
    final bool? updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (BuildContext context) => ReviewFormScreen(review: current),
      ),
    );
    if (!mounted || updated != true) {
      return;
    }
    await _loadReview();
  }

  Future<void> _confirmDelete() async {
    final Review? current = _review;
    if (current == null || _isDeleting) {
      return;
    }
    final String name = current.destinationName.trim().isEmpty
        ? 'Review ini'
        : '"${current.destinationName}"';

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
          title: const Text('Hapus review?'),
          content: Text('Review untuk $name akan dihapus permanen.'),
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
      await ReviewService.deleteReview(current.id);
      if (!mounted) {
        return;
      }
      showAppSnackBar(context, 'Review berhasil dihapus.');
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
        errorMessageFrom(error, 'Gagal menghapus review. Silakan coba lagi.'),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Review')),
      body: SafeArea(
        top: false,
        child: _isLoading
            ? const AppLoadingView(message: 'Memuat detail review...')
            : _error != null
            ? AppErrorView(message: _error!, onRetry: _loadReview)
            : _buildContent(context, _review!),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Review review) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String name = review.destinationName.trim().isEmpty
        ? 'Destinasi tanpa nama'
        : review.destinationName;
    final String comment = review.comment.trim().isEmpty
        ? 'Tanpa komentar'
        : review.comment;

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
                        Icons.rate_review_outlined,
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
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        for (int i = 1; i <= 5; i++)
                          Icon(
                            i <= review.rating
                                ? Icons.star_rounded
                                : Icons.star_border_rounded,
                            size: 22,
                            color: i <= review.rating
                                ? const Color(0xFFF59E0B)
                                : AppColors.textSecondary,
                          ),
                        const SizedBox(width: 8),
                        Text(
                          '${review.rating.clamp(0, 5)}/5',
                          style: textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Komentar',
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      comment,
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
                label: const Text('Ubah review'),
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
                label: Text(_isDeleting ? 'Menghapus...' : 'Hapus review'),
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
