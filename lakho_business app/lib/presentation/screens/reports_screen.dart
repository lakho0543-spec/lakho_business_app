import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lakho_business/core/services/local_database_service.dart';
import 'package:lakho_business/core/utils/helpers.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final LocalDatabaseService _dbService = LocalDatabaseService();
  
  DateTime _selectedDate = DateTime.now();
  Map<String, dynamic> _reportData = {
    'total_sales': 0.0,
    'total_expenses': 0.0,
    'net_profit': 0.0,
    'invoice_count': 0,
    'business_sales': {'wheat': 0.0, 'rice': 0.0, 'mustard': 0.0},
    'expense_by_category': {},
    'sales': [],
    'expenses': [],
  };
  bool _isLoading = false;
  
  @override
  void initState() {
    super.initState();
    _generateReport();
  }
  
  Future<void> _generateReport() async {
    setState(() => _isLoading = true);
    
    try {
      final db = await _dbService.database;
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      
      // Get sales for selected date
      final sales = await db.query(
        'sales',
        where: 'sale_date = ?',
        whereArgs: [dateStr],
      );
      
      // Get sale items
      double totalSales = 0.0;
      int invoiceCount = 0;
      Map<String, double> businessSales = {
        'wheat': 0.0,
        'rice': 0.0,
        'mustard': 0.0,
      };
      
      for (var sale in sales) {
        totalSales += sale['total_amount'] as double? ?? 0;
        invoiceCount++;
        
        final saleItems = await db.query(
          'sale_items',
          where: 'sale_id = ?',
          whereArgs: [sale['id']],
        );
        
        for (var item in saleItems) {
          final product = await db.query(
            'products',
            where: 'id = ?',
            whereArgs: [item['product_id']],
          );
          
          if (product.isNotEmpty) {
            final businessType = product.first['business_type'] as String? ?? '';
            final itemTotal = item['total_price'] as double? ?? 0;
            businessSales[businessType] = (businessSales[businessType] ?? 0) + itemTotal;
          }
        }
      }
      
      // Get expenses for selected date
      final expenses = await db.query(
        'expenses',
        where: 'expense_date = ?',
        whereArgs: [dateStr],
      );
      
      double totalExpenses = 0.0;
      Map<String, double> expenseByCategory = {};
      
      for (var expense in expenses) {
        final amount = expense['amount'] as double? ?? 0;
        totalExpenses += amount;
        
        final category = expense['category'] as String? ?? 'Other';
        expenseByCategory[category] = (expenseByCategory[category] ?? 0) + amount;
      }
      
      // Calculate profit
      final netProfit = totalSales - totalExpenses;
      
      setState(() {
        _reportData = {
          'date': _selectedDate,
          'total_sales': totalSales,
          'total_expenses': totalExpenses,
          'net_profit': netProfit,
          'invoice_count': invoiceCount,
          'business_sales': businessSales,
          'expense_by_category': expenseByCategory,
          'sales': sales,
          'expenses': expenses,
        };
        _isLoading = false;
      });
      
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }
  
  void _showDatePicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _generateReport();
      });
    }
  }
  
  Widget _buildSummaryCard() {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Date:',
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
                Text(
                  DateFormat('dd MMM yyyy').format(_selectedDate),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Sales
            _summaryRow(
              label: 'Total Sales',
              value: _reportData['total_sales'] as double,
              icon: Icons.shopping_cart,
              color: Colors.green,
            ),
            
            // Expenses
            _summaryRow(
              label: 'Total Expenses',
              value: _reportData['total_expenses'] as double,
              icon: Icons.money_off,
              color: Colors.red,
            ),
            
            const Divider(height: 30),
            
            // Net Profit
            _summaryRow(
              label: 'Net Profit',
              value: _reportData['net_profit'] as double,
              icon: Icons.account_balance_wallet,
              color: (_reportData['net_profit'] as double) >= 0 ? Colors.green : Colors.red,
              isProfit: true,
            ),
            
            const SizedBox(height: 20),
            
            // Invoice Count
            Chip(
              label: Text('${_reportData['invoice_count']} Invoices'),
              backgroundColor: Colors.blue[100],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _summaryRow({
    required String label,
    required double value,
    required IconData icon,
    required Color color,
    bool isProfit = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16),
            ),
          ),
          Text(
            Helpers.formatCurrency(value),
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isProfit
                  ? (value >= 0 ? Colors.green : Colors.red)
                  : color,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildBusinessSales() {
    final businessSales = _reportData['business_sales'] as Map<String, double>;
    
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sales by Business',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 15),
            
            // Wheat
            _businessSaleItem(
              label: '🌾 Wheat Business',
              value: businessSales['wheat'] ?? 0.0,
              color: const Color(0xFFFFA726),
              percentage: _getPercentage(businessSales['wheat'] ?? 0.0, _reportData['total_sales'] as double),
            ),
            
            // Rice
            _businessSaleItem(
              label: '🍚 Rice Business',
              value: businessSales['rice'] ?? 0.0,
              color: const Color(0xFF42A5F5),
              percentage: _getPercentage(businessSales['rice'] ?? 0.0, _reportData['total_sales'] as double),
            ),
            
            // Mustard
            _businessSaleItem(
              label: '🌻 Mustard Business',
              value: businessSales['mustard'] ?? 0.0,
              color: const Color(0xFFAB47BC),
              percentage: _getPercentage(businessSales['mustard'] ?? 0.0, _reportData['total_sales'] as double),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _businessSaleItem({
    required String label,
    required double value,
    required Color color,
    required double percentage,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 14),
              ),
              Text(
                Helpers.formatCurrency(value),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: percentage,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '${(percentage * 100).toStringAsFixed(1)}%',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  double _getPercentage(double value, double total) {
    return total > 0 ? value / total : 0;
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Business Reports'),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  // Date Selection
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Select Date',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                InkWell(
                                  onTap: _showDatePicker,
                                  child: Container(
                                    padding: const EdgeInsets.all(12.0),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: Colors.grey[300]!),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(Icons.calendar_today, size: 20, color: Colors.green),
                                        const SizedBox(width: 10),
                                        Text(
                                          DateFormat('dd MMM yyyy').format(_selectedDate),
                                          style: const TextStyle(fontSize: 16),
                                        ),
                                        const Spacer(),
                                        const Icon(Icons.arrow_drop_down, color: Colors.grey),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          ElevatedButton.icon(
                            onPressed: _generateReport,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Generate'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Summary Card
                  _buildSummaryCard(),
                  
                  const SizedBox(height: 20),
                  
                  // Business Sales
                  _buildBusinessSales(),
                  
                  const SizedBox(height: 20),
                  
                  // Recent Sales
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Recent Sales',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 10),
                          
                          (_reportData['sales'] as List).isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 20.0),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(Icons.receipt, size: 60, color: Colors.grey[300]),
                                        const SizedBox(height: 10),
                                        const Text(
                                          'No sales for selected date',
                                          style: TextStyle(color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ),
                                )
                              : Column(
                                  children: (_reportData['sales'] as List<dynamic>).map<Widget>((sale) {
                                    return ListTile(
                                      leading: CircleAvatar(
                                        backgroundColor: Colors.green[100],
                                        child: const Icon(Icons.receipt, color: Colors.green),
                                      ),
                                      title: Text(sale['customer_name'] as String? ?? 'Walk-in Customer'),
                                      subtitle: Text(sale['invoice_number'] as String? ?? ''),
                                      trailing: Text(
                                        Helpers.formatCurrency(sale['total_amount'] as double? ?? 0),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}