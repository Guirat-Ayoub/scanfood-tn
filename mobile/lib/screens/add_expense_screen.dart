import 'package:flutter/material.dart';

import '../models/product_model.dart';
import '../services/expense_service.dart';

class AddExpenseScreen extends StatefulWidget {
  final ProductModel? product;

  const AddExpenseScreen({super.key, this.product});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final ExpenseService _expenseService = ExpenseService();

  final _productNameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1');
  final _unitPriceController = TextEditingController();

  bool _isSaving = false;

  String _category = 'other';
  String _unit = 'pieces';
  DateTime _purchaseDate = DateTime.now();

  final Map<String, String> _categories = {
    'meat': 'Meat',
    'vegetables': 'Vegetables',
    'fruits': 'Fruits',
    'dairy': 'Dairy',
    'beverages': 'Beverages',
    'snacks': 'Snacks',
    'groceries': 'Groceries',
    'other': 'Other',
  };

  final Map<String, String> _units = {
    'pieces': 'Pieces',
    'kg': 'Kilograms (kg)',
    'g': 'Grams (g)',
    'L': 'Liters (L)',
    'ml': 'Milliliters (ml)',
    'pack': 'Pack',
    'other': 'Other',
  };

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    if (product != null) {
      _productNameController.text =
          product.productName?.trim().isNotEmpty == true
              ? product.productName!.trim()
              : '';

      _category = _suggestCategory(product.categories);
      _unit = _suggestUnit(product.quantity);
    } else {
      _category = 'vegetables';
      _unit = 'kg';
    }
  }

  String _suggestCategory(List<String> categories) {
    final text = categories.join(' ').toLowerCase();

    if (text.contains('meat') ||
        text.contains('beef') ||
        text.contains('chicken') ||
        text.contains('pork') ||
        text.contains('fish')) {
      return 'meat';
    }

    if (text.contains('vegetable')) return 'vegetables';
    if (text.contains('fruit')) return 'fruits';

    if (text.contains('dairy') ||
        text.contains('milk') ||
        text.contains('cheese') ||
        text.contains('yogurt')) {
      return 'dairy';
    }

    if (text.contains('beverage') ||
        text.contains('drink') ||
        text.contains('water') ||
        text.contains('juice')) {
      return 'beverages';
    }

    if (text.contains('snack') ||
        text.contains('chocolate') ||
        text.contains('candy') ||
        text.contains('chips')) {
      return 'snacks';
    }

    if (categories.isNotEmpty) return 'groceries';

    return 'other';
  }

  String _suggestUnit(String? quantity) {
    if (quantity == null) return 'pieces';

    final text = quantity.toLowerCase();

    if (text.contains('kg')) return 'kg';
    if (text.contains('mg') || text.contains(' g')) return 'g';
    if (text.contains('ml')) return 'ml';
    if (text.contains('l')) return 'L';

    return 'pieces';
  }

  @override
  void dispose() {
    _productNameController.dispose();
    _quantityController.dispose();
    _unitPriceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _purchaseDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (selectedDate != null) {
      setState(() {
        _purchaseDate = selectedDate;
      });
    }
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
    });

    try {
      await _expenseService.addExpense(
        productName: _productNameController.text.trim(),
        category: _category,
        quantity: double.parse(_quantityController.text),
        unit: _unit,
        unitPrice: double.parse(_unitPriceController.text),
        purchaseDate: _purchaseDate,
        source: widget.product == null ? 'manual' : 'scan',
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expense added successfully.'),
          backgroundColor: Color(0xFF176B45),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBarcodeEntry = widget.product != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F1),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F1),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF26372D)),
        title: Text(
          isBarcodeEntry ? 'Record Purchase' : 'Add Expense',
          style: const TextStyle(
            color: Color(0xFF26372D),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isBarcodeEntry) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F3EC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.qr_code_scanner,
                        color: Color(0xFF176B45),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Product detected: ${widget.product!.barcode}',
                          style: const TextStyle(
                            color: Color(0xFF176B45),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              _buildLabel('Product name'),
              TextFormField(
                controller: _productNameController,
                decoration: _inputDecoration('e.g. Tomatoes'),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter a product name.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Category'),
              DropdownButtonFormField<String>(
                value: _category,
                decoration: _inputDecoration('Select category'),
                items:
                    _categories.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _category = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Quantity'),
              TextFormField(
                controller: _quantityController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _inputDecoration('e.g. 2.5'),
                validator: (value) {
                  final quantity = double.tryParse(value ?? '');
                  if (quantity == null || quantity <= 0) {
                    return 'Enter a valid quantity greater than zero.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Unit'),
              DropdownButtonFormField<String>(
                value: _unit,
                decoration: _inputDecoration('Select unit'),
                items:
                    _units.entries.map((entry) {
                      return DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      );
                    }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _unit = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Unit price (DT)'),
              TextFormField(
                controller: _unitPriceController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _inputDecoration('e.g. 3.500'),
                validator: (value) {
                  final price = double.tryParse(value ?? '');
                  if (price == null || price < 0) {
                    return 'Enter a valid price.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              _buildLabel('Purchase date'),
              InkWell(
                onTap: _isSaving ? null : _selectDate,
                borderRadius: BorderRadius.circular(12),
                child: InputDecorator(
                  decoration: _inputDecoration('Purchase date'),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_purchaseDate.day.toString().padLeft(2, '0')}/'
                        '${_purchaseDate.month.toString().padLeft(2, '0')}/'
                        '${_purchaseDate.year}',
                      ),
                      const Icon(Icons.calendar_today_outlined, size: 18),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveExpense,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF176B45),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child:
                      _isSaving
                          ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                          : Text(
                            isBarcodeEntry
                                ? 'Confirm Purchase'
                                : 'Save Expense',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFF26372D),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.15)),
      ),
    );
  }
}
