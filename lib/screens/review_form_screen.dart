import 'package:flutter/material.dart';

import '../models/review.dart';
import '../services/review_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';

/// Form tambah dan ubah review destinasi.
class ReviewFormScreen extends StatefulWidget {
  const ReviewFormScreen({super.key, this.review});

  /// Jika `null`, form dipakai untuk menambah review baru.
  final Review? review;

  @override
  State<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends State<ReviewFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _commentController = TextEditingController();

  int _rating = 5;
  bool _isSubmitting = false;

  bool get _isEdit => widget.review != null;

  @override
  void initState() {
    super.initState();
    final Review? review = widget.review;
    if (review != null) {
      _destinationController.text = review.destinationName;
      _commentController.text = review.comment;
      _rating = review.rating.clamp(1, 5);
    }
  }

  @override
  void dispose() {
    _destinationController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) {
      return;
    }

    FocusScope.of(context).unfocus();
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final Review payload = Review(
      id: widget.review?.id ?? 0,
      destinationName: _destinationController.text.trim(),
      rating: _rating,
      comment: _commentController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isEdit) {
        await ReviewService.updateReview(payload);
      } else {
        await ReviewService.createReview(payload);
      }
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit ? 'Review berhasil diperbarui.' : 'Review berhasil ditambahkan.',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isSubmitting = false;
      });
      showAppSnackBar(
        context,
        errorMessageFrom(
          error,
          _isEdit
              ? 'Gagal memperbarui review. Silakan coba lagi.'
              : 'Gagal menambahkan review. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Review' : 'Tambah Review')),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    TextFormField(
                      controller: _destinationController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama destinasi',
                        hintText: 'Contoh: Pantai Kuta',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama destinasi wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _rating,
                      decoration: const InputDecoration(
                        labelText: 'Rating',
                        prefixIcon: Icon(Icons.star_outline_rounded),
                      ),
                      items: <DropdownMenuItem<int>>[
                        for (int i = 1; i <= 5; i++)
                          DropdownMenuItem<int>(
                            value: i,
                            child: Text('$i bintang'),
                          ),
                      ],
                      onChanged: _isSubmitting
                          ? null
                          : (int? value) {
                              if (value != null) {
                                setState(() {
                                  _rating = value;
                                });
                              }
                            },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _commentController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Komentar',
                        hintText: 'Ceritakan pengalamanmu di destinasi ini',
                        prefixIcon: Icon(Icons.comment_outlined),
                        alignLabelWithHint: true,
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Komentar wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _isSubmitting ? null : _submit,
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.surface,
                              ),
                            )
                          : Text(_isEdit ? 'Simpan perubahan' : 'Tambah review'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
