import 'package:flutter/material.dart';
import 'package:lakho_business/core/services/local_database_service.dart';
import 'package:lakho_business/core/utils/helpers.dart';

class AddStockScreen extends StatefulWidget {
  const AddStockScreen({super.key});

  @override
  State<AddStockScreen> createState() => _AddStockScreenState();
}

class _AddStockScreenState extends State<AddStockScreen> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  String _selectedBusiness = 'wheat';
  String _selectedProduct = '';
  double _quantity = 0;
  double _rate = 0;
  String _transactionType = 'PURCHASE';
  final TextEditingController _notesController = TextEditingController();
  
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _loadProducts();
  }
  
  Future<void> _loadProducts() async {
    final db = await _dbService.database;
    final products = await db.query(
      'products',
      where: 'business_type = ?',
      whereArgs: [_selectedBusiness],
    );
    
    setState(() {
      _products = products;
      if (products.isNotEmpty) {
        _selectedProduct = products.first['product_code'] as String;
      }
    });
  }
  
  Future<void> _addStock() async {
    if (_selectedProduct.isEmpty) {
      _showMessage('Please select a product');
      return;
    }
    
    if (_quantity <= 0) {
      _showMessage('Please enter valid quantity');
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final db = await _dbService.database;
      
      // Get product ID
      final product = await db.query(
        'products',
        where: 'product_code = ?',
        whereArgs: [_selectedProduct],
      );
      
      if (product.isEmpty) {
        _showMessage('Product not found');
        return;
      }
      
      final productId = product.first['id'] as int;
      final productName = product.first['name'] as String;
      final unit = product.first['unit'] as String;
      
      // Calculate quantity change
      final quantityChange = _transactionType == 'PURCHASE' || _transactionType == 'PRODUCTION' 
          ? _quantity 
          : -_quantity;
      
      // Update product stock
      final currentStock = product.first['current_stock'] as double? ?? 0;
      await db.update(
        'products',
        {'current_stock': currentStock + quantityChange},
        where: 'id = ?',
        whereArgs: [productId],
      );
      
      // Add stock transaction
      await db.insert('stock_transactions', {
        'product_id': productId,
        'transaction_type': _transactionType,
        'quantity': quantityChange,
        'rate': _rate,
        'notes': _notesController.text.isNotEmpty
            ? _notesController.text
            : '${_transactionType.toLowerCase()} of $_quantity $unit $productName',
      });
      
      // If purchase, update purchase rate
      if (_transactionType == 'PURCHASE' && _rate > 0) {
        await db.update(
          'products',
          {'purchase_rate': _rate},
          where: 'id = ?',
          whereArgs: [productId],
        );
      }
      
      _showSuccess('Stock updated successfully!');
      
      // Reset form
      setState(() {
        _quantity = 0;
        _rate = 0;
        _notesController.clear();
      });
      
      // Refresh product list
      await _loadProducts();
      
    } catch (e) {
      _showError('Error adding stock: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }
  
  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
  
  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
      ),
    );
  }
  
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }
  
  String _getBusinessName(String type) {
    switch (type) {
      case 'wheat': return '🌾 Wheat';
      case 'rice': return '🍚 Rice';
      case 'mustard': return '🌻 Mustard';
      default: return type;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Stock'),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Business Selection
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Business:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedBusiness,
                            onChanged: (value) {
                              setState(() {
                                _selectedBusiness = value!;
                                _loadProducts();
                              });
                            },
                            items: const [
                              DropdownMenuItem(value: 'wheat', child: Text('🌾 Wheat Business')),
                              DropdownMenuItem(value: 'rice', child: Text('🍚 Rice Business')),
                              DropdownMenuItem(value: 'mustard', child: Text('🌻 Mustard Business')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Product Selection
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Product:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: _selectedProduct,
                            onChanged: (value) {
                              setState(() {
                                _selectedProduct = value!;
                              });
                            },
                            items: _products.map((product) {
                              final stock = product['current_stock'] as double? ?? 0;
                              final unit = product['unit'] as String? ?? 'kg';
                              return DropdownMenuItem<String>(
                                value: product['product_code'] as String,
                                child: Text('${product['name']} (Stock: $stock $unit)'),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Transaction Type
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Transaction Type:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          DropdownButton<String>(
                            isExpanded: true,
                            value: _transactionType,
                            onChanged: (value) {
                              setState(() {
                                _transactionType = value!;
                              });
                            },
                            items: const [
                              DropdownMenuItem(value: 'PURCHASE', child: Text('📥 Purchase - Add Stock')),
                              DropdownMenuItem(value: 'PRODUCTION', child: Text('🏭 Production - Manufactured')),
                              DropdownMenuItem(value: 'WASTE', child: Text('🗑️ Waste/Loss - Reduce Stock')),
                              DropdownMenuItem(value: 'ADJUSTMENT', child: Text('📊 Adjustment - Correct Stock')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Quantity Input
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quantity:',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Enter quantity',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.numbers),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _quantity = double.tryParse(value) ?? 0;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Rate Input
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Rate (per unit):',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Enter rate per unit',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _rate = double.tryParse(value) ?? 0;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Notes
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Notes (Optional):',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Enter notes about this transaction',
                              border: OutlineInputBorder(),
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Total Calculation
                  Card(
                    elevation: 3,
                    color: Colors.blue[50],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Transaction:', style: TextStyle(color: Colors.grey)),
                              SizedBox(height: 5),
                              Text('Total Amount:', style: TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '$_quantity × ${Helpers.formatCurrency(_rate)}',
                                style: const TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                Helpers.formatCurrency(_quantity * _rate),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 25),
                  
                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _addStock,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'ADD STOCK',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}