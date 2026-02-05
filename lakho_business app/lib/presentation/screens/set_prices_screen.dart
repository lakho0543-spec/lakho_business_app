import 'package:flutter/material.dart';
import 'package:lakho_business/core/services/local_database_service.dart';
import 'package:lakho_business/core/utils/helpers.dart';

class SetPricesScreen extends StatefulWidget {
  const SetPricesScreen({super.key});

  @override
  State<SetPricesScreen> createState() => _SetPricesScreenState();
}

class _SetPricesScreenState extends State<SetPricesScreen> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  String _selectedBusiness = 'wheat';
  List<Map<String, dynamic>> _products = [];
  final Map<String, TextEditingController> _purchaseControllers = {};
  final Map<String, TextEditingController> _sellingControllers = {};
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
      orderBy: 'category, name',
    );
    
    // Initialize controllers
    for (var product in products) {
      final productCode = product['product_code'] as String;
      _purchaseControllers[productCode] = TextEditingController(
        text: (product['purchase_rate'] as double? ?? 0).toString(),
      );
      _sellingControllers[productCode] = TextEditingController(
        text: (product['selling_rate'] as double? ?? 0).toString(),
      );
    }
    
    setState(() {
      _products = products;
    });
  }
  
  Future<void> _savePrices() async {
    setState(() => _isLoading = true);
    
    try {
      final db = await _dbService.database;
      
      for (var product in _products) {
        final productCode = product['product_code'] as String;
        final purchaseRate = double.tryParse(_purchaseControllers[productCode]!.text) ?? 0;
        final sellingRate = double.tryParse(_sellingControllers[productCode]!.text) ?? 0;
        
        await db.update(
          'products',
          {
            'purchase_rate': purchaseRate,
            'selling_rate': sellingRate,
          },
          where: 'product_code = ?',
          whereArgs: [productCode],
        );
      }
      
      _showSuccess('Prices updated successfully!');
    } catch (e) {
      _showError('Error saving prices: $e');
    } finally {
      setState(() => _isLoading = false);
    }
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
  
  String _getBusinessTitle() {
    switch (_selectedBusiness) {
      case 'wheat':
        return '🌾 Wheat Products Prices';
      case 'rice':
        return '🍚 Rice Products Prices';
      case 'mustard':
        return '🌻 Mustard Products Prices';
      default:
        return 'Set Prices';
    }
  }
  
  Color _getBusinessColor() {
    switch (_selectedBusiness) {
      case 'wheat': return const Color(0xFFFFA726);
      case 'rice': return const Color(0xFF42A5F5);
      case 'mustard': return const Color(0xFFAB47BC);
      default: return Colors.green;
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getBusinessTitle()),
        backgroundColor: _getBusinessColor(),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _savePrices,
            tooltip: 'Save Prices',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Business Selection
                Card(
                  margin: const EdgeInsets.all(16.0),
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      children: [
                        Icon(Icons.business, color: _getBusinessColor()),
                        const SizedBox(width: 10),
                        const Text('Business:', style: TextStyle(fontWeight: FontWeight.bold)),
                        const SizedBox(width: 10),
                        DropdownButton<String>(
                          value: _selectedBusiness,
                          onChanged: (value) {
                            setState(() {
                              _selectedBusiness = value!;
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
                
                // Products List
                Expanded(
                  child: _products.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.price_change, size: 80, color: Colors.grey[300]),
                              const SizedBox(height: 20),
                              const Text(
                                'No products found',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final product = _products[index];
                            final productCode = product['product_code'] as String;
                            final unit = product['unit'] as String? ?? 'kg';
                            
                            return Card(
                              elevation: 3,
                              margin: const EdgeInsets.only(bottom: 12.0),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Product Info
                                    Row(
                                      children: [
                                        Container(
                                          width: 45,
                                          height: 45,
                                          decoration: BoxDecoration(
                                            color: _getBusinessColor().withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Icon(Icons.shopping_bag, color: _getBusinessColor()),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                product['name'] as String? ?? '',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                '${product['category']} • ${product['current_stock']} $unit',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Price Inputs
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Purchase Rate',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              TextFormField(
                                                controller: _purchaseControllers[productCode],
                                                keyboardType: TextInputType.number,
                                                decoration: InputDecoration(
                                                  hintText: '0.00',
                                                  border: const OutlineInputBorder(),
                                                  contentPadding: const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 10,
                                                  ),
                                                  suffixText: '/$unit',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        
                                        const SizedBox(width: 16),
                                        
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Selling Rate',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              TextFormField(
                                                controller: _sellingControllers[productCode],
                                                keyboardType: TextInputType.number,
                                                decoration: InputDecoration(
                                                  hintText: '0.00',
                                                  border: const OutlineInputBorder(),
                                                  contentPadding: const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 10,
                                                  ),
                                                  suffixText: '/$unit',
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    // Profit Margin
                                    if (_purchaseControllers[productCode]!.text.isNotEmpty &&
                                        _sellingControllers[productCode]!.text.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 12.0),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            const Text(
                                              'Profit Margin:',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                            Text(
                                              _calculateProfitMargin(
                                                _purchaseControllers[productCode]!.text,
                                                _sellingControllers[productCode]!.text,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
                
                // Save Button
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _savePrices,
                      icon: const Icon(Icons.save),
                      label: const Text(
                        'SAVE ALL PRICES',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
  
  String _calculateProfitMargin(String purchaseStr, String sellingStr) {
    final purchase = double.tryParse(purchaseStr) ?? 0;
    final selling = double.tryParse(sellingStr) ?? 0;
    
    if (purchase <= 0) return 'N/A';
    
    final profit = selling - purchase;
    final margin = (profit / purchase) * 100;
    
    return '${Helpers.formatCurrency(profit)} (${margin.toStringAsFixed(1)}%)';
  }
}