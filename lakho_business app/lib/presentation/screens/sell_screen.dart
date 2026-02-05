import 'package:flutter/material.dart';
import 'package:lakho_business/core/services/local_database_service.dart';
import 'package:lakho_business/core/utils/helpers.dart';

class SellScreen extends StatefulWidget {
  final String? initialBusiness;
  
  const SellScreen({super.key, this.initialBusiness});

  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  String _selectedBusiness = 'wheat';
  Map<String, dynamic>? _selectedProduct;
  double _quantity = 1;
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneController = TextEditingController();
  
  final List<Map<String, dynamic>> _cartItems = [];
  double _totalAmount = 0;
  
  List<Map<String, dynamic>> _businessProducts = [];
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    if (widget.initialBusiness != null) {
      _selectedBusiness = widget.initialBusiness!;
    }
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
      _businessProducts = products;
    });
  }
  
  void _addToCart() {
    if (_selectedProduct == null) {
      _showMessage('Please select a product');
      return;
    }
    
    if (_quantity <= 0) {
      _showMessage('Please enter valid quantity');
      return;
    }
    
    final currentStock = _selectedProduct!['current_stock'] as double? ?? 0;
    if (_quantity > currentStock) {
      _showMessage('Not enough stock available');
      return;
    }
    
    final productName = _selectedProduct!['name'] as String;
    final unit = _selectedProduct!['unit'] as String;
    final sellingRate = _selectedProduct!['selling_rate'] as double? ?? 0;
    final total = _quantity * sellingRate;
    
    setState(() {
      _cartItems.add({
        'product_id': _selectedProduct!['id'] as int,
        'name': productName,
        'quantity': _quantity,
        'unit': unit,
        'rate': sellingRate,
        'total': total,
        'current_stock': currentStock,
      });
      
      _totalAmount += total;
      _quantity = 1;
      _selectedProduct = null;
    });
    
    _showMessage('Added to cart');
  }
  
  void _removeFromCart(int index) {
    setState(() {
      _totalAmount -= _cartItems[index]['total'] as double;
      _cartItems.removeAt(index);
    });
  }
  
  Future<void> _processSale() async {
    if (_cartItems.isEmpty) {
      _showMessage('Cart is empty');
      return;
    }
    
    if (_customerNameController.text.isEmpty) {
      _showMessage('Please enter customer name');
      return;
    }
    
    setState(() => _isLoading = true);
    
    try {
      final db = await _dbService.database;
      
      // Create sale record
      final saleId = await db.insert('sales', {
        'invoice_number': Helpers.generateInvoiceNumber(),
        'customer_name': _customerNameController.text,
        'customer_phone': _customerPhoneController.text,
        'payment_type': 'cash',
        'total_amount': _totalAmount,
        'paid_amount': _totalAmount,
        'pending_amount': 0,
        'sale_date': DateTime.now().toIso8601String().split('T')[0],
      });
      
      // Add sale items and update stock
      for (var item in _cartItems) {
        await db.insert('sale_items', {
          'sale_id': saleId,
          'product_id': item['product_id'],
          'quantity': item['quantity'],
          'unit_price': item['rate'],
          'total_price': item['total'],
        });
        
        // Update product stock
        final currentStock = item['current_stock'] as double;
        await db.update(
          'products',
          {'current_stock': currentStock - (item['quantity'] as double)},
          where: 'id = ?',
          whereArgs: [item['product_id']],
        );
        
        // Add stock transaction
        await db.insert('stock_transactions', {
          'product_id': item['product_id'],
          'transaction_type': 'SALE',
          'quantity': -(item['quantity'] as double),
          'rate': item['rate'],
          'notes': 'Sold to ${_customerNameController.text}',
        });
      }
      
      _showSuccess('Sale completed successfully!');
      
      // Reset form
      setState(() {
        _cartItems.clear();
        _totalAmount = 0;
        _customerNameController.clear();
        _customerPhoneController.clear();
      });
      
    } catch (e) {
      _showError('Error processing sale: $e');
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
        title: const Text('Sell Products'),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Business Selection
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          const Icon(Icons.business, color: Colors.green),
                          const SizedBox(width: 10),
                          const Text('Business:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 10),
                          DropdownButton<String>(
                            value: _selectedBusiness,
                            onChanged: (value) {
                              setState(() {
                                _selectedBusiness = value!;
                                _selectedProduct = null;
                                _loadProducts();
                              });
                            },
                            items: const [
                              DropdownMenuItem(value: 'wheat', child: Text('🌾 Wheat')),
                              DropdownMenuItem(value: 'rice', child: Text('🍚 Rice')),
                              DropdownMenuItem(value: 'mustard', child: Text('🌻 Mustard')),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  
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
                          const Text('Select Product:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          DropdownButton<Map<String, dynamic>>(
                            isExpanded: true,
                            value: _selectedProduct,
                            hint: const Text('Choose a product'),
                            onChanged: (product) {
                              setState(() {
                                _selectedProduct = product;
                              });
                            },
                            items: _businessProducts.map((product) {
                              final stock = product['current_stock'] as double? ?? 0;
                              final unit = product['unit'] as String? ?? 'kg';
                              final rate = product['selling_rate'] as double? ?? 0;
                              return DropdownMenuItem<Map<String, dynamic>>(
                                value: product,
                                child: Text('${product['name']} ($stock $unit) - Rs. $rate/$unit'),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  
                  // Quantity Input
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          const Text('Quantity:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                hintText: 'Enter quantity',
                                border: const OutlineInputBorder(),
                                suffixText: _selectedProduct?['unit'] as String? ?? 'kg',
                              ),
                              initialValue: _quantity.toString(),
                              onChanged: (value) {
                                setState(() {
                                  _quantity = double.tryParse(value) ?? 1;
                                });
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  
                  // Add to Cart Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: _addToCart,
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Text('Add to Cart', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Cart Items
                  Expanded(
                    child: _cartItems.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.shopping_cart, size: 80, color: Colors.grey[300]),
                                const SizedBox(height: 20),
                                const Text(
                                  'Cart is empty',
                                  style: TextStyle(fontSize: 18, color: Colors.grey),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Add products to cart',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _cartItems.length,
                            itemBuilder: (context, index) {
                              final item = _cartItems[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.green[100],
                                    child: Text('${index + 1}'),
                                  ),
                                  title: Text(item['name'] as String),
                                  subtitle: Text('${item['quantity']} ${item['unit']} × Rs. ${item['rate']}/${item['unit']}'),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        Helpers.formatCurrency(item['total'] as double),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete, color: Colors.red),
                                        onPressed: () => _removeFromCart(index),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  
                  const SizedBox(height: 15),
                  
                  // Customer Details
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
                          const Text('Customer Details:', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _customerNameController,
                            decoration: const InputDecoration(
                              labelText: 'Customer Name',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.person),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextFormField(
                            controller: _customerPhoneController,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(
                              labelText: 'Phone (Optional)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.phone),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  
                  // Total and Checkout
                  Card(
                    elevation: 3,
                    color: Colors.green[50],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Amount:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            Helpers.formatCurrency(_totalAmount),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 15),
                  
                  // Checkout Button
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: _processSale,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'COMPLETE SALE',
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