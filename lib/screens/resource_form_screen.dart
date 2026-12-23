import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/budget.dart';
import '../models/expense.dart';
import '../models/packing_item.dart';
import '../services/budget_service.dart';
import '../services/expense_service.dart';
import '../services/packing_list_service.dart';
import '../utils/constants.dart';
import '../utils/ui_helpers.dart';
import 'travel_resource.dart';

class ResourceFormScreen extends StatefulWidget {
  const ResourceFormScreen({
    super.key,
    required this.resource,
    this.initialItem,
  });

  final TravelResource resource;
  final Object? initialItem;

  @override
  State<ResourceFormScreen> createState() => _ResourceFormScreenState();
}

class _ResourceFormScreenState extends State<ResourceFormScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _categoryController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  DateTime _date = DateTime.now();
  bool _isPacked = false;
  bool _isSubmitting = false;

  bool get _isEdit => widget.initialItem != null;

  @override
  void initState() {
    super.initState();
    switch (widget.initialItem) {
      case Expense value:
        _titleController.text = value.title;
        _categoryController.text = value.category;
        _amountController.text = _numberString(value.amount);
        _date = DateTime.tryParse(value.date) ?? DateTime.now();
        _dateController.text = _date.toIso8601String().split('T').first;
      case PackingItem value:
        _titleController.text = value.itemName;
        _quantityController.text = value.quantity.toString();
        _isPacked = value.isPacked;
      case Budget value:
        _titleController.text = value.title;
        _categoryController.text = value.category;
        _amountController.text = _numberString(value.limitAmount);
      case null:
        _quantityController.text = '1';
        _dateController.text = _date.toIso8601String().split('T').first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    _quantityController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final DateTime? selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected != null && mounted) {
      setState(() {
        _date = selected;
        _dateController.text = selected.toIso8601String().split('T').first;
      });
    }
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);
    try {
      switch (widget.resource) {
        case TravelResource.expenses:
          final Expense expense = Expense(
            id: _isEdit ? (widget.initialItem! as Expense).id : 0,
            title: _titleController.text.trim(),
            category: _categoryController.text.trim(),
            amount: double.parse(_amountController.text.trim()),
            date: _date.toIso8601String().split('T').first,
          );
          if (_isEdit) {
            await ExpenseService.updateExpense(expense);
          } else {
            await ExpenseService.createExpense(expense);
          }
        case TravelResource.packingLists:
          final PackingItem item = PackingItem(
            id: _isEdit ? (widget.initialItem! as PackingItem).id : 0,
            itemName: _titleController.text.trim(),
            quantity: int.parse(_quantityController.text.trim()),
            isPacked: _isPacked,
          );
          if (_isEdit) {
            await PackingListService.updatePackingList(item);
          } else {
            await PackingListService.createPackingList(item);
          }
        case TravelResource.budgets:
          final Budget budget = Budget(
            id: _isEdit ? (widget.initialItem! as Budget).id : 0,
            title: _titleController.text.trim(),
            limitAmount: double.parse(_amountController.text.trim()),
            category: _categoryController.text.trim(),
          );
          if (_isEdit) {
            await BudgetService.updateBudget(budget);
          } else {
            await BudgetService.createBudget(budget);
          }
      }
      if (!mounted) return;
      showAppSnackBar(
        context,
        '${widget.resource.label} berhasil ${_isEdit ? 'diperbarui' : 'ditambahkan'}.',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      showAppSnackBar(
        context,
        errorMessageFrom(
          error,
          'Gagal menyimpan ${widget.resource.label.toLowerCase()}.',
        ),
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          '${_isEdit ? 'Ubah' : 'Tambah'} ${widget.resource.label}',
        ),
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
                      decoration: InputDecoration(
                        labelText: widget.resource == TravelResource.packingLists
                            ? 'Nama item'
                            : 'Judul',
                        prefixIcon: Icon(widget.resource.icon),
                      ),
                      validator: _requiredValidator,
                    ),
                    const SizedBox(height: 16),
                    if (widget.resource == TravelResource.packingLists) ...<Widget>[
                      TextFormField(
                        controller: _quantityController,
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Jumlah',
                          prefixIcon: Icon(Icons.numbers_rounded),
                        ),
                        validator: (String? value) {
                          final int? quantity = int.tryParse(value?.trim() ?? '');
                          if (quantity == null || quantity < 1) {
                            return 'Jumlah minimal 1.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Sudah dikemas'),
                        value: _isPacked,
                        onChanged: _isSubmitting
                            ? null
                            : (bool value) =>
                                  setState(() => _isPacked = value),
                      ),
                    ] else ...<Widget>[
                      TextFormField(
                        controller: _categoryController,
                        enabled: !_isSubmitting,
                        textCapitalization: TextCapitalization.words,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Kategori',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        validator: _requiredValidator,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _amountController,
                        enabled: !_isSubmitting,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.allow(
                            RegExp(r'^\d*\.?\d{0,2}$'),
                          ),
                        ],
                        decoration: InputDecoration(
                          labelText: widget.resource == TravelResource.expenses
                              ? 'Jumlah pengeluaran'
                              : 'Batas pengeluaran',
                          prefixText: 'Rp ',
                          prefixIcon: const Icon(
                            Icons.account_balance_wallet_outlined,
                          ),
                        ),
                        validator: (String? value) {
                          final double? amount = double.tryParse(
                            value?.trim() ?? '',
                          );
                          if (amount == null || amount < 0) {
                            return 'Masukkan jumlah yang valid.';
                          }
                          return null;
                        },
                      ),
                      if (widget.resource == TravelResource.expenses) ...<Widget>[
                        const SizedBox(height: 16),
                        TextFormField(
                          readOnly: true,
                          enabled: !_isSubmitting,
                          controller: _dateController,
                          onTap: _chooseDate,
                          decoration: const InputDecoration(
                            labelText: 'Tanggal',
                            prefixIcon: Icon(Icons.calendar_today_outlined),
                          ),
                        ),
                      ],
                    ],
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
                          : Text(_isEdit ? 'Simpan perubahan' : 'Tambah'),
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

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) return 'Bagian ini wajib diisi.';
    return null;
  }
}

String _numberString(double value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toString();
