import 'package:flutter/material.dart';

import '../models/bucket_list.dart';
import '../services/bucket_list_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';

/// Form tambah dan ubah bucket list.
class BucketListFormScreen extends StatefulWidget {
  const BucketListFormScreen({super.key, this.bucketList});

  /// Jika `null`, form dipakai untuk menambah bucket list baru.
  final BucketList? bucketList;

  @override
  State<BucketListFormScreen> createState() => _BucketListFormScreenState();
}

class _BucketListFormScreenState extends State<BucketListFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  late DateTime _targetDate;
  bool _isSubmitting = false;

  bool get _isEdit => widget.bucketList != null;

  @override
  void initState() {
    super.initState();
    final BucketList? item = widget.bucketList;
    final DateTime? parsed = item == null
        ? null
        : DateTime.tryParse(item.targetDate.trim());
    _targetDate = parsed ?? DateTime.now();
    if (item != null) {
      _placeController.text = item.placeName;
      _notesController.text = item.notes;
    }
    _dateController.text = _formatDate(_targetDate);
  }

  @override
  void dispose() {
    _placeController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _targetDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) {
      setState(() {
        _targetDate = selected;
        _dateController.text = _formatDate(selected);
      });
    }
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

    final BucketList payload = BucketList(
      id: widget.bucketList?.id ?? 0,
      placeName: _placeController.text.trim(),
      targetDate: _formatDate(_targetDate),
      notes: _notesController.text.trim(),
    );

    setState(() {
      _isSubmitting = true;
    });

    try {
      if (_isEdit) {
        await BucketListService.updateBucketList(payload);
      } else {
        await BucketListService.createBucketList(payload);
      }
      if (!mounted) {
        return;
      }
      showAppSnackBar(
        context,
        _isEdit
            ? 'Bucket list berhasil diperbarui.'
            : 'Bucket list berhasil ditambahkan.',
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
              ? 'Gagal memperbarui bucket list. Silakan coba lagi.'
              : 'Gagal menambahkan bucket list. Silakan coba lagi.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Ubah Bucket List' : 'Tambah Bucket List'),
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
                      controller: _placeController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Nama tempat',
                        hintText: 'Contoh: Danau Toba',
                        prefixIcon: Icon(Icons.place_outlined),
                      ),
                      validator: (String? value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Nama tempat wajib diisi.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      enabled: !_isSubmitting,
                      onTap: _chooseDate,
                      decoration: const InputDecoration(
                        labelText: 'Target tanggal',
                        prefixIcon: Icon(Icons.event_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _notesController,
                      enabled: !_isSubmitting,
                      textCapitalization: TextCapitalization.sentences,
                      minLines: 3,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        hintText: 'Rencana atau hal yang ingin dilakukan',
                        prefixIcon: Icon(Icons.notes_rounded),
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
                              _isEdit ? 'Simpan perubahan' : 'Tambah tempat',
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

String _formatDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}
