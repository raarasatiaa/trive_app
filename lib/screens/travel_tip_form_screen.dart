import 'package:flutter/material.dart';

import '../models/travel_tip.dart';
import '../services/travel_tip_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';

/// Form tambah dan ubah tips perjalanan.
class TravelTipFormScreen extends StatefulWidget {
  const TravelTipFormScreen({super.key, this.tip});

  /// Jika `null`, form dipakai untuk menambah tips baru.
  final TravelTip? tip;

  @override
  State<TravelTipFormScreen> createState() => _TravelTipFormScreenState();
}

class _TravelTipFormScreenState extends State<TravelTipFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();

  bool _isSubmitting = false;

  bool get _isEdit => widget.tip != null;

  @override
  void initState() {
    super.initState();
    final TravelTip? tip = widget.tip;
    if (tip != null) {
      _titleController.text = tip.title;
      _categoryController.text = tip.category;
      _contentController.text = tip.content;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _contentController.dispose();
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

    final TravelTip payload = TravelTip(
      id: widget.tip?.id ?? 0,
      title: _titleController.text.trim(),
      category: _categoryController.text.trim(),
      content: _contentController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isEdit) {
        await TravelTipService.updateTravelTip(payload);
      } else {
        await TravelTipService.createTravelTip(payload);
      }
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit
            ? 'Tips perjalanan berhasil diperbarui.'
            : 'Tips perjalanan berhasil ditambahkan.',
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
              ? 'Gagal memperbarui tips perjalanan. Silakan coba lagi.'
              : 'Gagal menambahkan tips perjalanan. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Travel Tips' : 'Tambah Travel Tips'),
      ),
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
                      controller: _titleController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Judul',
                        hintText: 'Contoh: Pesan tiket lebih awal',
                        prefixIcon: Icon(Icons.title_rounded),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Judul wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _categoryController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Kategori',
                        hintText: 'Contoh: Transportasi',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Kategori wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _contentController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 4,
                      maxLines: 10,
                      decoration: const InputDecoration(
                        labelText: 'Isi tips',
                        hintText: 'Tulis informasi atau tips perjalanan',
                        prefixIcon: Icon(Icons.notes_rounded),
                        alignLabelWithHint: true,
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Isi tips wajib diisi.';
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
                          : Text(
                              _isEdit ? 'Simpan perubahan' : 'Tambah tips',
                            ),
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
