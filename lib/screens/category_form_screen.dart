import 'package:flutter/material.dart';

import '../models/category.dart';
import '../services/category_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';

/// Form tambah dan ubah kategori.
class CategoryFormScreen extends StatefulWidget {
  const CategoryFormScreen({super.key, this.category});

  /// Jika `null`, form dipakai untuk menambah kategori baru.
  final Category? category;

  @override
  State<CategoryFormScreen> createState() => _CategoryFormScreenState();
}

class _CategoryFormScreenState extends State<CategoryFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  bool _isSubmitting = false;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    final Category? category = widget.category;
    if (category != null) {
      _nameController.text = category.name;
      _descriptionController.text = category.description;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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

    final Category payload = Category(
      id: widget.category?.id ?? 0,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isEdit) {
        await CategoryService.updateCategory(payload);
      } else {
        await CategoryService.createCategory(payload);
      }
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit
            ? 'Kategori berhasil diperbarui.'
            : 'Kategori berhasil ditambahkan.',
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
              ? 'Gagal memperbarui kategori. Silakan coba lagi.'
              : 'Gagal menambahkan kategori. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Kategori' : 'Tambah Kategori'),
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
                      controller: _nameController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama kategori',
                        hintText: 'Contoh: Pantai',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama kategori wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi (opsional)',
                        hintText: 'Jelaskan jenis destinasi pada kategori ini.',
                        alignLabelWithHint: true,
                      ),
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
                              _isEdit ? 'Simpan perubahan' : 'Tambah kategori',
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
