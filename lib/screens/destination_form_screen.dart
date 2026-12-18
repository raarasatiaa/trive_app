import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/category.dart';
import '../models/city.dart';
import '../models/destination.dart';
import '../services/category_service.dart';
import '../services/city_service.dart';
import '../services/destination_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';

/// Form tambah dan ubah destinasi.
class DestinationFormScreen extends StatefulWidget {
  const DestinationFormScreen({super.key, this.destination});

  /// Jika `null`, form dipakai untuk menambah destinasi baru.
  final Destination? destination;

  @override
  State<DestinationFormScreen> createState() => _DestinationFormScreenState();
}

class _DestinationFormScreenState extends State<DestinationFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _ticketPriceController = TextEditingController();
  final TextEditingController _imageUrlController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  List<Category> _categories = <Category>[];
  List<City> _cities = <City>[];
  int? _categoryId;
  int? _cityId;
  bool _isLoadingOptions = true;
  bool _isSubmitting = false;
  String? _optionsError;

  bool get _isEdit => widget.destination != null;

  @override
  void initState() {
    super.initState();
    final Destination? destination = widget.destination;
    if (destination != null) {
      _nameController.text = destination.name;
      _locationController.text = destination.location;
      _ticketPriceController.text = destination.ticketPrice.toString();
      _imageUrlController.text = destination.imageUrl;
      _descriptionController.text = destination.description;
      _categoryId = destination.categoryId;
      _cityId = destination.cityId;
    }
    _loadOptions(showLoader: false);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _ticketPriceController.dispose();
    _imageUrlController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadOptions({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isLoadingOptions = true;
        _optionsError = null;
      });
    }

    try {
      final List<Category> categories = await CategoryService.getCategories();
      final List<City> cities = await CityService.getCities();
      if (!mounted) {
        return;
      }

      final List<Category> categoryOptions = List<Category>.of(categories);
      final List<City> cityOptions = List<City>.of(cities);

      final int? selectedCategoryId = _categoryId;
      if (selectedCategoryId != null &&
          !categoryOptions.any(
            (Category category) => category.id == selectedCategoryId,
          )) {
        categoryOptions.add(
          Category(
            id: selectedCategoryId,
            name: 'Kategori #$selectedCategoryId',
          ),
        );
      }

      final int? selectedCityId = _cityId;
      if (selectedCityId != null &&
          !cityOptions.any((City city) => city.id == selectedCityId)) {
        cityOptions.add(
          City(id: selectedCityId, name: 'Kota #$selectedCityId'),
        );
      }

      setState(() {
        _categories = categoryOptions;
        _cities = cityOptions;
        _isLoadingOptions = false;
        _optionsError = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _isLoadingOptions = false;
        _optionsError = errorMessageFrom(
          error,
          'Gagal memuat pilihan kategori dan kota. Silakan coba lagi.',
        );
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting || _isLoadingOptions || _optionsError != null) {
      return;
    }

    FocusScope.of(context).unfocus();
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    final int? categoryId = _categoryId;
    final int? cityId = _cityId;
    if (categoryId == null || cityId == null) {
      return;
    }

    final Destination payload = Destination(
      id: widget.destination?.id ?? 0,
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      ticketPrice: int.tryParse(_ticketPriceController.text.trim()) ?? 0,
      imageUrl: _imageUrlController.text.trim(),
      description: _descriptionController.text.trim(),
      categoryId: categoryId,
      cityId: cityId,
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isEdit) {
        await DestinationService.updateDestination(payload);
      } else {
        await DestinationService.createDestination(payload);
      }
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit
            ? 'Destinasi berhasil diperbarui.'
            : 'Destinasi berhasil ditambahkan.',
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
              ? 'Gagal memperbarui destinasi. Silakan coba lagi.'
              : 'Gagal menambahkan destinasi. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool canSubmit =
        !_isSubmitting && !_isLoadingOptions && _optionsError == null;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Destinasi' : 'Tambah Destinasi'),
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
                    TextFormField(
                      controller: _locationController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Lokasi',
                        hintText: 'Contoh: Kuta, Badung',
                        prefixIcon: Icon(Icons.location_on_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Lokasi wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ticketPriceController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                        labelText: 'Harga tiket',
                        hintText: 'Contoh: 50000',
                        prefixText: 'Rp ',
                        prefixIcon: Icon(Icons.confirmation_number_outlined),
                      ),
                      validator: (String? value) {
                        final String raw = value?.trim() ?? '';
                        if (raw.isEmpty) {
                          return 'Harga tiket wajib diisi.';
                        }
                        if (int.tryParse(raw) == null) {
                          return 'Harga tiket harus berupa angka bulat.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    if (_isLoadingOptions)
                      const _OptionsLoading()
                    else if (_optionsError != null)
                      _OptionsError(
                        message: _optionsError!,
                        onRetry: _loadOptions,
                      )
                    else ...<Widget>[
                      DropdownButtonFormField<int>(
                        initialValue: _categoryId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: _categories
                            .map(
                              (Category category) => DropdownMenuItem<int>(
                                value: category.id,
                                child: Text(
                                  category.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _isSubmitting
                            ? null
                            : (int? value) {
                                setState(() {
                                  _categoryId = value;
                                });
                              },
                        validator: (int? value) {
                          if (value == null) {
                            return 'Kategori wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<int>(
                        initialValue: _cityId,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          labelText: 'Kota',
                          prefixIcon: Icon(Icons.location_city_outlined),
                        ),
                        items: _cities
                            .map(
                              (City city) => DropdownMenuItem<int>(
                                value: city.id,
                                child: Text(
                                  city.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: _isSubmitting
                            ? null
                            : (int? value) {
                                setState(() {
                                  _cityId = value;
                                });
                              },
                        validator: (int? value) {
                          if (value == null) {
                            return 'Kota wajib dipilih.';
                          }
                          return null;
                        },
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _imageUrlController,
                      enabled: !_isSubmitting,
                      keyboardType: TextInputType.url,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'URL gambar (opsional)',
                        hintText: 'https://contoh.com/gambar.jpg',
                        prefixIcon: Icon(Icons.image_outlined),
                      ),
                      validator: (String? value) {
                        final String url = value?.trim() ?? '';
                        if (url.isEmpty) {
                          return null;
                        }
                        final Uri? uri = Uri.tryParse(url);
                        if (uri == null ||
                            !(uri.scheme == 'http' || uri.scheme == 'https') ||
                            uri.host.isEmpty) {
                          return 'URL gambar harus diawali http:// atau https://.';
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
                        hintText: 'Ceritakan daya tarik destinasi ini.',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: canSubmit ? _submit : null,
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
                              _isEdit ? 'Simpan perubahan' : 'Tambah destinasi',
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

class _OptionsLoading extends StatelessWidget {
  const _OptionsLoading();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Memuat pilihan kategori dan kota...',
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

class _OptionsError extends StatelessWidget {
  const _OptionsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.error_outline_rounded,
                size: 20,
                color: AppColors.error,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Gagal memuat pilihan',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.error,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Muat ulang'),
          ),
        ],
      ),
    );
  }
}
