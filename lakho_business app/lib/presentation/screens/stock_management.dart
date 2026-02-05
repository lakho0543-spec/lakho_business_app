import 'package:flutter/material.dart';
import 'package:lakho_business/core/services/local_database_service.dart';
import 'package:lakho_business/core/utils/helpers.dart';

class StockManagement extends StatefulWidget {
  final String businessType;
  
  const StockManagement({super.key, required this.businessType});
  
  @override
  State<StockManagement> createState() => _StockManagementState();
}

class _StockManagementState extends State<StockManagement> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  List<Map<String, dynamic>> _products = [];
  bool _isLoading = true;
  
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
      whereArgs: [widget.businessType],
      orderBy: 'category, name',
    );
    
    setState(() {
      _products = products;
      _isLoading = false;
    });
  }
  
  String _getBusinessTitle() {
    switch (widget.businessType) {
      case 'wheat':
        return '🌾 Wheat Business Stock';
      case 'rice':
        return '🍚 Rice Business Stock';
      case 'mustard':
        return '🌻 Mustard Business Stock';
      default:
        return 'Stock Management';
    }
  }
  
  Color _getStockColor(double currentStock, double minStock) {
    if (currentStock <= 0) return Colors.red;
    if (currentStock <= minStock) return Colors.orange;
    return Colors.green;
  }
  
  String _getStockStatus(double currentStock, double minStock) {
    if (currentStock <= 0) return 'Out of Stock';
    if (currentStock <= minStock) return 'Low Stock';
    return 'In Stock';
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_getBusinessTitle()),
        backgroundColor: _getBusinessColor(),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory, size: 80, color: Colors.grey[300]),
                      const SizedBox(height: 20),
                      const Text(
                        'No products found',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Add products to get started',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadProducts,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      final currentStock = product['current_stock'] as double? ?? 0;
                      final minStock = product['min_stock'] as double? ?? 0;
                      final stockColor = _getStockColor(currentStock, minStock);
                      final stockStatus = _getStockStatus(currentStock, minStock);
                      final unit = product['unit'] as String? ?? 'kg';
                      
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Header
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          product['name'] as String? ?? '',
                                          style: const TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          product['category'] as String? ?? '',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: stockColor.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(color: stockColor),
                                    ),
                                    child: Text(
                                      stockStatus,
                                      style: TextStyle(
                                        color: stockColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 15),
                              
                              // Stock Information
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _stockInfoItem(
                                    title: 'Current Stock',
                                    value: '$currentStock $unit',
                                    icon: Icons.inventory,
                                    color: Colors.blue,
                                  ),
                                  _stockInfoItem(
                                    title: 'Min. Stock',
                                    value: '$minStock $unit',
                                    icon: Icons.warning,
                                    color: Colors.orange,
                                  ),
                                  _stockInfoItem(
                                    title: 'Purchase Rate',
                                    value: '${Helpers.formatCurrency(product['purchase_rate'] as double? ?? 0)}/$unit',
                                    icon: Icons.shopping_cart,
                                    color: Colors.purple,
                                  ),
                                  _stockInfoItem(
                                    title: 'Selling Rate',
                                    value: '${Helpers.formatCurrency(product['selling_rate'] as double? ?? 0)}/$unit',
                                    icon: Icons.sell,
                                    color: Colors.green,
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 15),
                              
                              // Progress Bar
                              LinearProgressIndicator(
                                value: minStock > 0 ? currentStock / (minStock * 2) : 0,
                                backgroundColor: Colors.grey[200],
                                valueColor: AlwaysStoppedAnimation<Color>(stockColor),
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              
                              const SizedBox(height: 5),
                              
                              // Progress Text
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$currentStock $unit',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: stockColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    'Min: $minStock $unit',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
  
  Color _getBusinessColor() {
    switch (widget.businessType) {
      case 'wheat': return const Color(0xFFFFA726);
      case 'rice': return const Color(0xFF42A5F5);
      case 'mustard': return const Color(0xFFAB47BC);
      default: return Colors.green;
    }
  }
  
  Widget _stockInfoItem({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
          textAlign: TextAlign.center,
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 10,
            color: Colors.grey,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}