class AppConstants {
  // App Information
  static const String appName = 'Lakho Business';
  static const String companyName = 'Lakho Family Business';
  
  // Business Types
  static const List<String> businessTypes = ['wheat', 'rice', 'mustard'];
  
  // User Roles
  static const List<String> userRoles = ['admin', 'seller'];
  
  // Units (Mustard Oil in KGS)
  static const List<String> units = ['kg', 'quintal', 'liter', 'piece', 'sack'];
  
  // Product Categories (Oil in KGS)
  static const Map<String, List<String>> productCategories = {
    'wheat': ['Wheat Grain', 'Wheat Flour', 'Animal Feed', 'Wheat Bran'],
    'rice': ['Paddy', 'Full Grain', 'Medium Grain', 'Small Grain', 'Broken Rice', 'Rice Husk'],
    'mustard': ['Mustard Seeds', 'Mustard Oil', 'Khal'],
  };
  
  // Expense Categories
  static const List<String> expenseCategories = [
    'Labour',
    'Electricity',
    'Transport',
    'Milling',
    'Polishing',
    'Packaging',
    'Maintenance',
    'Other'
  ];
  
  // Payment Types
  static const List<String> paymentTypes = ['Cash', 'Credit', 'Bank Transfer', 'Mobile Payment'];
  
  // Business Colors
  static const Map<String, int> businessColors = {
    'wheat': 0xFFFFA726,
    'rice': 0xFF42A5F5,
    'mustard': 0xFFAB47BC,
  };
}