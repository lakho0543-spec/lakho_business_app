import 'package:flutter/material.dart';
import 'sell_screen.dart';
import 'sale_item_widget.dart'; 

class SellerDashboard extends StatelessWidget {
  final String userName;
  
  const SellerDashboard({super.key, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $userName'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.point_of_sale, size: 30, color: Colors.blue),
                const SizedBox(width: 10),
                Text(
                  'Seller Dashboard',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // Quick Sell Section
            const Text(
              'Quick Sell',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              'Select business to start selling',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 15),
            
            // Sell Buttons
            _sellButton(
              icon: Icons.grain,
              title: 'Sell Wheat Products',
              subtitle: 'Flour, Animal Feed, Bran',
              color: const Color(0xFFFFA726),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SellScreen(initialBusiness: 'wheat'),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 10),
            
            _sellButton(
              icon: Icons.rice_bowl,
              title: 'Sell Rice Products',
              subtitle: 'Full Grain, Medium, Small, Broken',
              color: const Color(0xFF42A5F5),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SellScreen(initialBusiness: 'rice'),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 10),
            
            _sellButton(
              icon: Icons.water_drop,
              title: 'Sell Mustard Products',
              subtitle: 'Oil (kg), Khal',
              color: const Color(0xFFAB47BC),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SellScreen(initialBusiness: 'mustard'),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 25),
            
            // Today's Summary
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
                      "Today's Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _summaryItem(
                          label: 'Total Sales',
                          value: 'Rs. 0',
                          icon: Icons.currency_rupee,
                          color: Colors.green,
                        ),
                        _summaryItem(
                          label: 'Invoices',
                          value: '0',
                          icon: Icons.receipt,
                          color: Colors.blue,
                        ),
                        _summaryItem(
                          label: 'Customers',
                          value: '0',
                          icon: Icons.people,
                          color: Colors.purple,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Recent Sales
            const Text(
              'Recent Sales',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                children: const [
                  SaleItemWidget(
                    customer: 'Ali Store',
                    amount: 850,
                    time: '10:30 AM',
                    items: '10kg Flour',
                  ),
                  SaleItemWidget(
                    customer: 'Local Customer',
                    amount: 150,
                    time: '11:15 AM',
                    items: '1kg Rice',
                  ),
                  SaleItemWidget(
                    customer: 'Ahmed Shop',
                    amount: 700,
                    time: '12:00 PM',
                    items: '2kg Oil',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sellButton({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withAlpha(38),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 30),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(25),
                ),
                child: const Text(
                  'SELL',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryItem({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withAlpha(38),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }
}