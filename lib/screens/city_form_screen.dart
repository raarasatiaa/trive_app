import 'package:flutter/material.dart';

import '../models/city.dart';
import '../services/city_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';

/// Form tambah dan ubah kota.
class CityFormScreen extends StatefulWidget {
  const CityFormScreen({super.key, this.city});

  /// Jika `null`, form dipakai untuk menambah kota baru.
  final City? city;

  @override
  State<CityFormScreen> createState() => _CityFormScreenState();
}

class _CityFormScreenState extends State<CityFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _provinceController = TextEditingController();

  bool _isSubmitting = false;

  bool get _isEdit => widget.city != null;

  @override
  void initState() {
    super.initState();
    final City? city = widget.city;
    if (city != null) {
      _nameController.text = city.name;
      _provinceController.text = city.province;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _provinceController.dispose();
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

    final City payload = City(
      id: widget.city?.id ?? 0,
      name: _nameController.text.trim(),
      province: _provinceController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isEdit) {
        await CityService.updateCity(payload);
      } else {
        await CityService.createCity(payload);
      }
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit ? 'Kota berhasil diperbarui.' : 'Kota berhasil ditambahkan.',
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
              ? 'Gagal memperbarui kota. Silakan coba lagi.'
              : 'Gagal menambahkan kota. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Kota' : 'Tambah Kota')),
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
                        labelText: 'Nama kota',
                        hintText: 'Contoh: Denpasar',
                        prefixIcon: Icon(Icons.location_city_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama kota wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _provinceController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      decoration: const InputDecoration(
                        labelText: 'Provinsi',
                        hintText: 'Contoh: Bali',
                        prefixIcon: Icon(Icons.map_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Provinsi wajib diisi.';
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
                          : Text(_isEdit ? 'Simpan perubahan' : 'Tambah kota'),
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
