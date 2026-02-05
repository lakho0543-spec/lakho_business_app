import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class LocalDatabaseService {
  static final LocalDatabaseService _instance = LocalDatabaseService._internal();
  factory LocalDatabaseService() => _instance;
  LocalDatabaseService._internal();
  
  static Database? _database;
  
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }
  
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'lakho_business.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }
  
  Future<void> _createTables(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE NOT NULL,
        full_name TEXT,
        role TEXT DEFAULT 'seller',
        password_hash TEXT,
        business_type TEXT DEFAULT 'all',
        is_active INTEGER DEFAULT 1,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Products table (OIL IN KGS)
    await db.execute('''
      CREATE TABLE IF NOT EXISTS products (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_code TEXT UNIQUE NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        unit TEXT DEFAULT 'kg',
        business_type TEXT NOT NULL,
        current_stock REAL DEFAULT 0,
        min_stock REAL DEFAULT 10,
        purchase_rate REAL DEFAULT 0,
        selling_rate REAL DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Sales table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sales (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        invoice_number TEXT,
        customer_name TEXT,
        customer_phone TEXT,
        payment_type TEXT DEFAULT 'cash',
        total_amount REAL DEFAULT 0,
        paid_amount REAL DEFAULT 0,
        pending_amount REAL DEFAULT 0,
        sale_date DATE DEFAULT CURRENT_DATE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Sale items table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS sale_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sale_id INTEGER,
        product_id INTEGER,
        quantity REAL NOT NULL,
        unit_price REAL NOT NULL,
        total_price REAL DEFAULT 0,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
        FOREIGN KEY (product_id) REFERENCES products(id)
      )
    ''');
    
    // Stock transactions table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS stock_transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        transaction_type TEXT,
        quantity REAL NOT NULL,
        rate REAL,
        notes TEXT,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (product_id) REFERENCES products(id)
      )
    ''');
    
    // Expenses table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        expense_date DATE DEFAULT CURRENT_DATE,
        category TEXT,
        description TEXT NOT NULL,
        amount REAL NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
      )
    ''');
    
    // Daily rates table
    await db.execute('''
      CREATE TABLE IF NOT EXISTS daily_rates (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        product_id INTEGER,
        rate_date DATE DEFAULT CURRENT_DATE,
        purchase_rate REAL,
        selling_rate REAL,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (product_id) REFERENCES products(id)
      )
    ''');
    
    // Insert default data
    await _insertDefaultData(db);
  }
  
  Future<void> _insertDefaultData(Database db) async {
    // Insert default users
    final users = [
      {'username': 'abdulmalik', 'full_name': 'Abdul Malik', 'role': 'admin', 'password_hash': 'malik123'},
      {'username': 'imtiaz', 'full_name': 'Imtiaz', 'role': 'admin', 'password_hash': 'imtiaz123'},
      {'username': 'abdulwaris', 'full_name': 'Abdul Waris', 'role': 'seller', 'password_hash': 'waris123'},
      {'username': 'bilal', 'full_name': 'Bilal', 'role': 'seller', 'password_hash': 'bilal123'},
    ];
    
    for (var user in users) {
      await db.insert('users', user);
    }
    
    // Insert default products (MUSTARD OIL IN KGS)
    final products = [
      // Wheat products
      {'product_code': 'WHT-RAW', 'name': 'Wheat Grain', 'category': 'Raw Material', 'unit': 'quintal', 'business_type': 'wheat', 'min_stock': 20},
      {'product_code': 'WHT-FLOUR', 'name': 'Wheat Flour', 'category': 'Finished Product', 'unit': 'kg', 'business_type': 'wheat', 'min_stock': 100},
      {'product_code': 'WHT-FEED', 'name': 'Animal Feed', 'category': 'Byproduct', 'unit': 'kg', 'business_type': 'wheat', 'min_stock': 50},
      {'product_code': 'WHT-BRAN', 'name': 'Wheat Bran', 'category': 'Byproduct', 'unit': 'kg', 'business_type': 'wheat', 'min_stock': 30},
      
      // Rice products
      {'product_code': 'RIC-PADDY', 'name': 'Paddy Rice', 'category': 'Raw Material', 'unit': 'kg', 'business_type': 'rice', 'min_stock': 200},
      {'product_code': 'RIC-FULL', 'name': 'Full Grain Rice', 'category': 'Finished Product', 'unit': 'kg', 'business_type': 'rice', 'min_stock': 100},
      {'product_code': 'RIC-MEDIUM', 'name': 'Medium Grain Rice', 'category': 'Finished Product', 'unit': 'kg', 'business_type': 'rice', 'min_stock': 50},
      {'product_code': 'RIC-SMALL', 'name': 'Small Grain Rice', 'category': 'Finished Product', 'unit': 'kg', 'business_type': 'rice', 'min_stock': 30},
      {'product_code': 'RIC-BROKEN', 'name': 'Broken Rice', 'category': 'Byproduct', 'unit': 'kg', 'business_type': 'rice', 'min_stock': 10},
      {'product_code': 'RIC-HUSK', 'name': 'Rice Husk', 'category': 'Waste', 'unit': 'kg', 'business_type': 'rice', 'min_stock': 0},
      
      // Mustard products (OIL IN KGS)
      {'product_code': 'MUS-SEEDS', 'name': 'Mustard Seeds', 'category': 'Raw Material', 'unit': 'kg', 'business_type': 'mustard', 'min_stock': 100},
      {'product_code': 'MUS-OIL', 'name': 'Mustard Oil', 'category': 'Finished Product', 'unit': 'kg', 'business_type': 'mustard', 'min_stock': 50},
      {'product_code': 'MUS-KHAL', 'name': 'Khal (Oil Cake)', 'category': 'Byproduct', 'unit': 'kg', 'business_type': 'mustard', 'min_stock': 100},
    ];
    
    for (var product in products) {
      await db.insert('products', product);
    }
  }
  
  // Helper methods
  Future<int> insert(String table, Map<String, dynamic> data) async {
    final db = await database;
    return await db.insert(table, data);
  }
  
  Future<List<Map<String, dynamic>>> query(String table, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.query(table, where: where, whereArgs: whereArgs);
  }
  
  Future<int> update(String table, Map<String, dynamic> data, {String? where, List<dynamic>? whereArgs}) async {
    final db = await database;
    return await db.update(table, data, where: where, whereArgs: whereArgs);
  }
  
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}