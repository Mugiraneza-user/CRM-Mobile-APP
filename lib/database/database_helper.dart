// lib/database/database_helper.dart
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/chat.dart';
import '../models/user.dart';
import '/models/product.dart';
import '/models/lead.dart';
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, 'customer_connect.db');

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createTables,
      onUpgrade: _upgradeDatabase,
    );
  }

  // Future<Database> _initDatabase() async {
  //   final documentsDirectory = await getApplicationDocumentsDirectory();
  //   final path = join(documentsDirectory.path, 'customer_connect.db');
  //
  //   return await openDatabase(
  //     path,
  //     version: 5, // Increment version for leads table
  //     onCreate: _createTables,
  //     onUpgrade: _upgradeDatabase,
  //   );
  // }

  Future<void> _createTables(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        lastLogin TEXT,
        isActive INTEGER DEFAULT 1
      )
    ''');

    // Customers table
    await db.execute('''
      CREATE TABLE customers(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        name TEXT NOT NULL,
        email TEXT,
        phone TEXT,
        address TEXT,
        company TEXT,
        status TEXT DEFAULT 'Active',
        notes TEXT,
        createdAt TEXT,
        updatedAt TEXT,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Interactions table
    await db.execute('''
      CREATE TABLE interactions(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        leadId INTEGER,
        userId INTEGER,
        type TEXT NOT NULL,
        notes TEXT,
        amount REAL,
        date TEXT NOT NULL,
        duration INTEGER,
        followUpDate TEXT,
        FOREIGN KEY (leadId) REFERENCES customers (id) ON DELETE CASCADE,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');

    // Leads table (NEW)
    await db.execute('''
      CREATE TABLE leads(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT,
        company TEXT NOT NULL,
        score REAL DEFAULT 5.0,
        status TEXT DEFAULT 'new',
        notes TEXT,
        source TEXT,
        interestLevel TEXT DEFAULT 'medium',
        budget REAL,
        timeline TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
        await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        name TEXT NOT NULL,
        category TEXT NOT NULL,
        price REAL NOT NULL,
        stock INTEGER NOT NULL DEFAULT 0,
        lowStockThreshold INTEGER DEFAULT 10,
        sku TEXT,
        description TEXT,
        imageUrl TEXT,
        costPrice REAL,
        supplier TEXT,
        barcode TEXT,
        weight REAL,
        dimensions TEXT,
        isActive INTEGER DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT,
        FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
  CREATE TABLE sales(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userId INTEGER NOT NULL,
    customerId INTEGER NOT NULL,
    saleNumber TEXT UNIQUE NOT NULL,
    totalAmount REAL NOT NULL,
    taxAmount REAL DEFAULT 0,
    discountAmount REAL DEFAULT 0,
    finalAmount REAL NOT NULL,
    paymentMethod TEXT DEFAULT 'cash',
    status TEXT DEFAULT 'completed',
    notes TEXT,
    createdAt TEXT NOT NULL,
    updatedAt TEXT,
    FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE,
    FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE SET NULL
  )
''');
    await db.execute('''
  CREATE TABLE sale_items(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    saleId INTEGER NOT NULL,
    productId INTEGER NOT NULL,
    productName TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unitPrice REAL NOT NULL,
    totalPrice REAL NOT NULL,
    FOREIGN KEY (saleId) REFERENCES sales (id) ON DELETE CASCADE,
    FOREIGN KEY (productId) REFERENCES products (id) ON DELETE CASCADE
  )
''');

    // Create indexes
    await db.execute('CREATE INDEX idx_user_email ON users(email)');
    await db.execute('CREATE INDEX idx_customer_user ON customers(userId)');
    await db.execute('CREATE INDEX idx_customer_status ON customers(status)');
    await db.execute('CREATE INDEX idx_leads_user ON leads(userId)');
    await db.execute('CREATE INDEX idx_leads_status ON leads(status)');
    await db.execute('CREATE INDEX idx_leads_score ON leads(score)');
    await db.execute('CREATE INDEX idx_leads_created ON leads(createdAt)');
    await db.execute('CREATE INDEX idx_products_user ON products(userId)');
    await db.execute('CREATE INDEX idx_products_category ON products(category)');
    await db.execute('CREATE INDEX idx_products_stock ON products(stock)');
    await db.execute('CREATE INDEX idx_customers_user ON customers(userId)');
    await db.execute('CREATE INDEX idx_sales_user ON sales(userId)');
    await db.execute('CREATE INDEX idx_sales_customer ON sales(customerId)');
    await db.execute('CREATE INDEX idx_sale_items_sale ON sale_items(saleId)');
    await db.execute('CREATE INDEX idx_sale_items_product ON sale_items(productId)');
  }

  Future<void> _upgradeDatabase(Database db, int oldVersion, int newVersion) async {
    print('🔧 Upgrading database from version $oldVersion to $newVersion');

    // Handle each version increment step by step
    for (int version = oldVersion + 1; version <= newVersion; version++) {
      print('  → Applying version $version changes...');
      if (version == 2) {
        // Add users table if upgrading from version 1
        await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT UNIQUE NOT NULL,
          password TEXT NOT NULL,
          createdAt TEXT NOT NULL,
          lastLogin TEXT,
          isActive INTEGER DEFAULT 1
        )
      ''');

        // Add userId column to customers table
        await db.execute(
            'ALTER TABLE customers ADD COLUMN userId INTEGER DEFAULT 1');
        await db.execute('CREATE INDEX idx_customer_user ON customers(userId)');
      }

      if (version == 3) {
        // Add leads table for version 3
        await db.execute('''
        CREATE TABLE leads(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId INTEGER NOT NULL,
          name TEXT NOT NULL,
          email TEXT NOT NULL,
          phone TEXT,
          company TEXT NOT NULL,
          score REAL DEFAULT 5.0,
          status TEXT DEFAULT 'new',
          notes TEXT,
          source TEXT,
          interestLevel TEXT DEFAULT 'medium',
          budget REAL,
          timeline TEXT,
          createdAt TEXT NOT NULL,
          updatedAt TEXT,
          FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
        )
      ''');

        // Create indexes for leads
        await db.execute('CREATE INDEX idx_leads_user ON leads(userId)');
        await db.execute('CREATE INDEX idx_leads_status ON leads(status)');
        await db.execute('CREATE INDEX idx_leads_score ON leads(score)');
        await db.execute('CREATE INDEX idx_leads_created ON leads(createdAt)');
      }
      if (version == 4) {
        // Add products table for version 4
        await db.execute('''
    CREATE TABLE products(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      userId INTEGER NOT NULL,
      name TEXT NOT NULL,
      category TEXT NOT NULL,
      price REAL NOT NULL,
      stock INTEGER NOT NULL DEFAULT 0,
      lowStockThreshold INTEGER DEFAULT 10,
      sku TEXT,
      description TEXT,
      imageUrl TEXT,
      costPrice REAL,
      supplier TEXT,
      barcode TEXT,
      weight REAL,
      dimensions TEXT,
      isActive INTEGER DEFAULT 1,
      createdAt TEXT NOT NULL,
      updatedAt TEXT,
      FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE
    )
  ''');

        await db.execute('CREATE INDEX idx_products_user ON products(userId)');
        await db.execute(
            'CREATE INDEX idx_products_category ON products(category)');
        await db.execute('CREATE INDEX idx_products_stock ON products(stock)');
      }
      if (version == 5) {
        // Create sales table
        await db.execute('''
  CREATE TABLE IF NOT EXISTS sales(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userId INTEGER NOT NULL,
    customerId INTEGER,
    saleNumber TEXT UNIQUE NOT NULL,
    totalAmount REAL NOT NULL,
    taxAmount REAL DEFAULT 0,
    discountAmount REAL DEFAULT 0,
    finalAmount REAL NOT NULL,
    paymentMethod TEXT DEFAULT 'cash',
    status TEXT DEFAULT 'completed',
    notes TEXT,
    createdAt TEXT NOT NULL,
    updatedAt TEXT,
    FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE,
    FOREIGN KEY (customerId) REFERENCES customers (id) ON DELETE SET NULL
  )
  ''');

        // Create sale_items table
        await db.execute('''
  CREATE TABLE IF NOT EXISTS sale_items(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    saleId INTEGER NOT NULL,
    productId INTEGER NOT NULL,
    productName TEXT NOT NULL,
    quantity INTEGER NOT NULL,
    unitPrice REAL NOT NULL,
    totalPrice REAL NOT NULL,
    FOREIGN KEY (saleId) REFERENCES sales (id) ON DELETE CASCADE,
    FOREIGN KEY (productId) REFERENCES products (id) ON DELETE CASCADE
  )
  ''');
        // In lib/database/database_helper.dart

// Add to the _createTables method:
        await db.execute('''
  CREATE TABLE chats(
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    userId INTEGER NOT NULL,
    name TEXT NOT NULL,
    message TEXT NOT NULL,
    date TEXT NOT NULL,
    avatarUrl TEXT,
    unread INTEGER DEFAULT 0,
    isGroup INTEGER DEFAULT 0,
    leadId INTEGER,
    createdAt TEXT NOT NULL,
    updatedAt TEXT,
    FOREIGN KEY (userId) REFERENCES users (id) ON DELETE CASCADE,
    FOREIGN KEY (leadId) REFERENCES leads (id) ON DELETE CASCADE
  )
''');

        await db.execute('CREATE INDEX idx_chats_user ON chats(userId)');
        await db.execute('CREATE INDEX idx_chats_lead ON chats(leadId)');

        // Indexes
        await db.execute('CREATE INDEX IF NOT EXISTS idx_sales_user ON sales(userId)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_sales_customer ON sales(customerId)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_sale_items_sale ON sale_items(saleId)');
        await db.execute('CREATE INDEX IF NOT EXISTS idx_sale_items_product ON sale_items(productId)');
      }

    }
  }
  Future<void> debugDatabaseLocation() async {
    final databasesPath = await getDatabasesPath();
    print('Database path: $databasesPath');

    final dir = Directory(databasesPath);
    final files = dir.listSync();

    print('Files in database directory:');
    for (var file in files) {
      print('  - ${file.path}');
    }
  }


  // Add CRUD operations for chats:

// Get recent chats for a user
  Future<List<Chat>> getRecentChats(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'chats',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'date DESC',
      limit: 10,
    );
    return List.generate(maps.length, (i) => Chat.fromMap(maps[i]));
  }

// Get chats with leads/customers
  Future<List<Chat>> getLeadChats(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
    SELECT c.*, l.name as leadName, l.email 
    FROM chats c
    LEFT JOIN leads l ON c.leadId = l.id
    WHERE c.userId = ? AND c.isGroup = 0
    ORDER BY c.date DESC
  ''', [userId]);

    return maps.map((map) {
      final leadName = map['leadName'] as String?;
      return Chat.fromMap(map).copyWith(
        name: leadName ?? map['name'] as String,
      );
    }).toList();
  }

// Get group chats
  Future<List<Chat>> getGroupChats(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'chats',
      where: 'userId = ? AND isGroup = 1',
      whereArgs: [userId],
      orderBy: 'date DESC',
    );
    return List.generate(maps.length, (i) => Chat.fromMap(maps[i]));
  }

// Insert a new chat
  Future<int> insertChat(Chat chat) async {
    final db = await database;
    return await db.insert('chats', chat.toMap());
  }

// Update chat (mark as read)
  Future<int> updateChatReadStatus(int id, int userId, bool read) async {
    final db = await database;
    return await db.update(
      'chats',
      {
        'unread': read ? 0 : 1,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

// Delete a chat
  Future<int> deleteChat(int id, int userId) async {
    final db = await database;
    return await db.delete(
      'chats',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

// Create initial chats from leads
  Future<void> createChatsFromLeads(int userId) async {
    final db = await database;

    // Get all leads for the user
    final leads = await getLeadsByUserId(userId);

    for (final lead in leads) {
      // Check if chat already exists for this lead
      final existingChat = await db.query(
        'chats',
        where: 'userId = ? AND leadId = ?',
        whereArgs: [userId, lead.id],
      );

      if (existingChat.isEmpty) {
        // Create a new chat entry for this lead
        final chat = Chat(
          name: lead.name,
          message: 'Hello! How can I help you?',
          date: DateTime.now().toIso8601String(),
          avatarUrl: 'https://ui-avatars.com/api/?name=${lead.name}&background=0175FF&color=fff',
          unread: false,
          isGroup: false,
          userId: userId,
          leadId: lead.id,
        );

        await insertChat(chat);
      }
    }
  }
  // ======================
// PRODUCTS CRUD OPERATIONS
// ======================
  Future<void> debugDatabaseInfo() async {
    final db = await database;

    print('=== DATABASE DEBUG INFO ===');

    // Get database version
    final version = await db.getVersion();
    print('Database version: $version');

    // List all tables
    final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
    );
    print('All tables:');
    for (var table in tables) {
      print('  - ${table['name']}');
    }

    // Check products table columns
    try {
      final productsColumns = await db.rawQuery('PRAGMA table_info(products)');
      print('Products table columns (${productsColumns.length}):');
      for (var column in productsColumns) {
        print('  ${column['name']} - ${column['type']}');
      }
    } catch (e) {
      print('Cannot read products table: $e');
    }
  }
// Insert a new product
  Future<int> insertProduct(Product product) async {
    final db = await database;
    return await db.insert('products', product.toMap());
  }

// Get all products for a specific user
  Future<List<Product>> getProductsByUserId(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'userId = ? AND isActive = 1',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

// Get products by category
  Future<List<Product>> getProductsByCategory(int userId, String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'userId = ? AND category = ? AND isActive = 1',
      whereArgs: [userId, category],
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

// Update a product
  Future<int> updateProduct(Product product) async {
    final db = await database;
    return await db.update(
      'products',
      {
        ...product.toMap(),
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [product.id, product.userId],
    );
  }

// Soft delete a product (mark as inactive)
  Future<int> deleteProduct(int id, int userId) async {
    final db = await database;
    return await db.update(
      'products',
      {
        'isActive': 0,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

// Hard delete a product (permanent)
  Future<int> hardDeleteProduct(int id, int userId) async {
    final db = await database;
    return await db.delete(
      'products',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

// Get product count for a specific user
  Future<int> getProductCount(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM products WHERE userId = ? AND isActive = 1',
        [userId]
    );
    return result.isNotEmpty ? (result.first['count'] as int?) ?? 0 : 0;
  }

// Get low stock products count
  Future<int> getLowStockCount(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM products WHERE userId = ? AND isActive = 1 AND stock <= lowStockThreshold AND stock > 0',
        [userId]
    );
    return result.isNotEmpty ? (result.first['count'] as int?) ?? 0 : 0;
  }

// Get out of stock products count
  Future<int> getOutOfStockCount(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM products WHERE userId = ? AND isActive = 1 AND stock = 0',
        [userId]
    );
    return result.isNotEmpty ? (result.first['count'] as int?) ?? 0 : 0;
  }

// Get total stock value
  Future<double> getTotalStockValue(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT SUM(price * stock) as total FROM products WHERE userId = ? AND isActive = 1',
        [userId]
    );
    return result.isNotEmpty ? (result.first['total'] as double?) ?? 0.0 : 0.0;
  }

// Search products
  Future<List<Product>> searchProducts(int userId, String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
    SELECT * FROM products 
    WHERE userId = ? AND isActive = 1 AND (name LIKE ? OR category LIKE ? OR sku LIKE ? OR description LIKE ?)
    ORDER BY createdAt DESC
  ''', [userId, '%$query%', '%$query%', '%$query%', '%$query%']);
    return List.generate(maps.length, (i) => Product.fromMap(maps[i]));
  }

// Get product statistics
  Future<Map<String, dynamic>> getProductStatistics(int userId) async {
    final db = await database;

    // Total products
    final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM products WHERE userId = ? AND isActive = 1',
        [userId]
    );

    // Low stock products
    final lowStockResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM products WHERE userId = ? AND isActive = 1 AND stock <= lowStockThreshold AND stock > 0',
        [userId]
    );

    // Out of stock products
    final outOfStockResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM products WHERE userId = ? AND isActive = 1 AND stock = 0',
        [userId]
    );

    // Total stock value
    final stockValueResult = await db.rawQuery(
        'SELECT SUM(price * stock) as total FROM products WHERE userId = ? AND isActive = 1',
        [userId]
    );

    // Average price
    final avgPriceResult = await db.rawQuery(
        'SELECT AVG(price) as avg FROM products WHERE userId = ? AND isActive = 1',
        [userId]
    );

    return {
      'total': totalResult.isNotEmpty ? (totalResult.first['count'] as int?) ?? 0 : 0,
      'lowStock': lowStockResult.isNotEmpty ? (lowStockResult.first['count'] as int?) ?? 0 : 0,
      'outOfStock': outOfStockResult.isNotEmpty ? (outOfStockResult.first['count'] as int?) ?? 0 : 0,
      'totalStockValue': stockValueResult.isNotEmpty ? (stockValueResult.first['total'] as double?) ?? 0.0 : 0.0,
      'averagePrice': avgPriceResult.isNotEmpty ? (avgPriceResult.first['avg'] as double?) ?? 0.0 : 0.0,
    };
  }

// Update product stock
  Future<int> updateProductStock(int id, int userId, int newStock) async {
    final db = await database;
    return await db.update(
      'products',
      {
        'stock': newStock,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

// Get product by ID
  Future<Product?> getProductById(int id, int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'products',
      where: 'id = ? AND userId = ? AND isActive = 1',
      whereArgs: [id, userId],
    );
    if (maps.isNotEmpty) {
      return Product.fromMap(maps.first);
    }
    return null;
  }



// ======================
// USER CRUD OPERATIONS
// ======================

// Insert a new user
  Future<int> insertUser(User user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

// Get user by email
  Future<User?> getUserByEmail(String email) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'email = ? AND isActive = 1',
      whereArgs: [email],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

// Get user by ID
  Future<User?> getUserById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'users',
      where: 'id = ? AND isActive = 1',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return User.fromMap(maps.first);
    }
    return null;
  }

// Update user's last login
  Future<void> updateLastLogin(int userId) async {
    final db = await database;
    await db.update(
      'users',
      {'lastLogin': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

// Validate user credentials
  Future<User?> validateUser(String email, String password) async {
    final user = await getUserByEmail(email);
    if (user != null && user.password == password) { // Simple comparison - consider hashing
      await updateLastLogin(user.id!);
      return user;
    }
    return null;
  }





  // ======================
  // LEADS CRUD OPERATIONS
  // ======================

  // Insert a new lead
  Future<int> insertLead(Lead lead) async {
    final db = await database;
    return await db.insert('leads', lead.toMap());
  }

  // Get all leads for a specific user
  Future<List<Lead>> getLeadsByUserId(int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'leads',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
  }

  // Get leads by status for a specific user
  Future<List<Lead>> getLeadsByStatus(int userId, String status) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'leads',
      where: 'userId = ? AND status = ?',
      whereArgs: [userId, status],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
  }

  // Update a lead
  Future<int> updateLead(Lead lead) async {
    final db = await database;
    return await db.update(
      'leads',
      lead.toMap(),
      where: 'id = ? AND userId = ?',
      whereArgs: [lead.id, lead.userId],
    );
  }

  // Delete a lead
  Future<int> deleteLead(int id, int userId) async {
    final db = await database;
    return await db.delete(
      'leads',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Get lead count for a specific user
  Future<int> getLeadCount(int userId) async {
    final db = await database;
    final count = await db.rawQuery(
        'SELECT COUNT(*) FROM leads WHERE userId = ?',
        [userId]
    );
    return Sqflite.firstIntValue(count) ?? 0;
  }

  // Get qualified lead count for a specific user
  Future<int> getQualifiedLeadCount(int userId) async {
    final db = await database;
    final count = await db.rawQuery(
        'SELECT COUNT(*) FROM leads WHERE userId = ? AND status = ?',
        [userId, 'qualified']
    );
    return Sqflite.firstIntValue(count) ?? 0;
  }

  // Search leads for a specific user
  Future<List<Lead>> searchLeads(int userId, String query) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.rawQuery('''
      SELECT * FROM leads 
      WHERE userId = ? AND (name LIKE ? OR email LIKE ? OR company LIKE ? OR phone LIKE ?)
      ORDER BY createdAt DESC
    ''', [userId, '%$query%', '%$query%', '%$query%', '%$query%']);
    return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
  }

  // Get lead by ID
  Future<Lead?> getLeadById(int id, int userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'leads',
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
    if (maps.isNotEmpty) {
      return Lead.fromMap(maps.first);
    }
    return null;
  }

  // Update lead status
  Future<int> updateLeadStatus(int id, int userId, String status) async {
    final db = await database;
    return await db.update(
      'leads',
      {
        'status': status,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Update lead score
  Future<int> updateLeadScore(int id, int userId, double score) async {
    final db = await database;
    return await db.update(
      'leads',
      {
        'score': score,
        'updatedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ? AND userId = ?',
      whereArgs: [id, userId],
    );
  }

  // Get leads statistics
  // Get leads statistics
  Future<Map<String, dynamic>> getLeadsStatistics(int userId) async {
    final db = await database;

    // Total leads
    final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM leads WHERE userId = ?',
        [userId]
    );
    final total = totalResult.isNotEmpty ? (totalResult.first['count'] as int?) ?? 0 : 0;

    // Qualified leads
    final qualifiedResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM leads WHERE userId = ? AND status = ?',
        [userId, 'qualified']
    );
    final qualified = qualifiedResult.isNotEmpty ? (qualifiedResult.first['count'] as int?) ?? 0 : 0;

    // New leads (last 7 days)
    final weekAgo = DateTime.now().subtract(const Duration(days: 7)).toIso8601String();
    final newResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM leads WHERE userId = ? AND createdAt >= ?',
        [userId, weekAgo]
    );
    final newLast7Days = newResult.isNotEmpty ? (newResult.first['count'] as int?) ?? 0 : 0;

    // Average score
    final avgScoreResult = await db.rawQuery(
        'SELECT AVG(score) as avg FROM leads WHERE userId = ?',
        [userId]
    );
    final averageScore = avgScoreResult.isNotEmpty
        ? (avgScoreResult.first['avg'] as double?) ?? 0.0
        : 0.0;

    return {
      'total': total,
      'qualified': qualified,
      'newLast7Days': newLast7Days,
      'averageScore': averageScore,
    };
  }

  // Get leads by date range
  Future<List<Lead>> getLeadsByDateRange(int userId, DateTime start, DateTime end) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'leads',
      where: 'userId = ? AND createdAt BETWEEN ? AND ?',
      whereArgs: [userId, start.toIso8601String(), end.toIso8601String()],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Lead.fromMap(maps[i]));
  }

  // Clear all leads for a user (for testing)
  Future<int> clearUserLeads(int userId) async {
    final db = await database;
    return await db.delete(
      'leads',
      where: 'userId = ?',
      whereArgs: [userId],
    );
  }
  // ======================
// SALES OPERATIONS
// ======================

// Insert a new sale with transaction
  Future<int> insertSale({
    required int userId,
    required int leadId,
    required String saleNumber,
    required double totalAmount,
    required double finalAmount,
    required List<Map<String, dynamic>> items,
  }) async {
    final db = await database;

    return await db.transaction((txn) async {
      // 1. Insert sale record
      final saleId = await txn.insert('sales', {
        'userId': userId,
        'customerId': leadId,
        'saleNumber': saleNumber,
        'totalAmount': totalAmount,
        'taxAmount': 0,
        'discountAmount': 0,
        'finalAmount': finalAmount,
        'paymentMethod': 'cash',
        'status': 'completed',
        'createdAt': DateTime.now().toIso8601String(),
      });

      // 2. Insert sale items and update product stock
      for (var item in items) {
        await txn.insert('sale_items', {
          'saleId': saleId,
          'productId': item['productId'],
          'productName': item['productName'],
          'quantity': item['quantity'],
          'unitPrice': item['unitPrice'],
          'totalPrice': item['totalPrice'],
        });

        // Update product stock
        await txn.rawUpdate(
            'UPDATE products SET stock = stock - ? WHERE id = ? AND userId = ?',
            [item['quantity'], item['productId'], userId]
        );
      }

      return saleId;
    });
  }

// Get sales for a user
  Future<List<Map<String, dynamic>>> getSalesByUserId(int userId) async {
    final db = await database;

    final sales = await db.rawQuery('''
    SELECT 
      s.*,
      l.name as customerName,
      l.email as customerEmail
    FROM sales s
    LEFT JOIN leads l ON s.customerId = l.id
    WHERE s.userId = ?
    ORDER BY s.createdAt DESC
  ''', [userId]);

    // Get items for each sale
    for (var sale in sales) {
      final items = await db.query(
        'sale_items',
        where: 'saleId = ?',
        whereArgs: [sale['id']],
      );
      sale['items'] = items;
    }

    return sales;
  }

// Get sales statistics
  Future<Map<String, dynamic>> getSalesStatistics(int userId) async {
    final db = await database;

    // Total sales count
    final totalSalesResult = await db.rawQuery(
        'SELECT COUNT(*) as count FROM sales WHERE userId = ?',
        [userId]
    );

    // Total revenue
    final totalRevenueResult = await db.rawQuery(
        'SELECT SUM(finalAmount) as total FROM sales WHERE userId = ?',
        [userId]
    );

    // Today's sales
    final today = DateTime.now();
    final todayStart = DateTime(today.year, today.month, today.day).toIso8601String();
    final todayEnd = DateTime(today.year, today.month, today.day, 23, 59, 59).toIso8601String();

    final todaySalesResult = await db.rawQuery(
        'SELECT SUM(finalAmount) as total FROM sales WHERE userId = ? AND createdAt BETWEEN ? AND ?',
        [userId, todayStart, todayEnd]
    );

    // Average sale amount
    final avgSaleResult = await db.rawQuery(
        'SELECT AVG(finalAmount) as avg FROM sales WHERE userId = ?',
        [userId]
    );

    return {
      'totalSales': totalSalesResult.isNotEmpty ? (totalSalesResult.first['count'] as int?) ?? 0 : 0,
      'totalRevenue': totalRevenueResult.isNotEmpty ? (totalRevenueResult.first['total'] as double?) ?? 0.0 : 0.0,
      'todayRevenue': todaySalesResult.isNotEmpty ? (todaySalesResult.first['total'] as double?) ?? 0.0 : 0.0,
      'averageSale': avgSaleResult.isNotEmpty ? (avgSaleResult.first['avg'] as double?) ?? 0.0 : 0.0,
    };
  }
  // Get sales with items for a specific user
  Future<List<Map<String, dynamic>>> getSalesWithItems(int userId) async {
    final db = await database;

    // Get sales
    final sales = await db.query(
      'sales',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
    );

    final salesWithItems = <Map<String, dynamic>>[];

    for (var sale in sales) {
      // Get sale items
      final items = await db.query(
        'sale_items',
        where: 'saleId = ?',
        whereArgs: [sale['id']],
      );

      // Get customer name from leads table
      final customerResult = await db.query(
        'leads',
        where: 'id = ? AND userId = ?',
        whereArgs: [sale['customerId'], userId],
      );

      final customerName = customerResult.isNotEmpty
          ? customerResult.first['name'] as String
          : 'Unknown Customer';

      salesWithItems.add({
        'sale': sale,
        'items': items,
        'customerName': customerName,
      });
    }

    return salesWithItems;
  }
  // Get recent sales with limit
  Future<List<Map<String, dynamic>>> getRecentSales(int userId, {int limit = 10}) async {
    final db = await database;

    final sales = await db.query(
      'sales',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'createdAt DESC',
      limit: limit,
    );

    final recentSales = <Map<String, dynamic>>[];

    for (var sale in sales) {
      // Get customer name
      String customerName = 'Unknown Customer';
      if (sale['customerId'] != null) {
        final customerResult = await db.query(
          'customers',
          where: 'id = ? AND userId = ?',
          whereArgs: [sale['customerId'], userId],
        );

        if (customerResult.isNotEmpty) {
          customerName = customerResult.first['name'] as String;
        }
      }

      // Get item count
      final itemCountResult = await db.rawQuery(
          'SELECT COUNT(*) as count FROM sale_items WHERE saleId = ?',
          [sale['id']]
      );

      final itemCount = itemCountResult.isNotEmpty
          ? (itemCountResult.first['count'] as int?) ?? 0
          : 0;

      recentSales.add({
        ...sale,
        'customerName': customerName,
        'itemCount': itemCount,
      });
    }

    return recentSales;
  }

  // Add these methods to your DatabaseHelper class

// Get sales count for any period
  Future<int> getSalesCount(int userId, {DateTime? startDate, DateTime? endDate}) async {
    try {
      final db = await database;

      String whereClause = 'userId = ? AND status IN ("completed", "Completed")';
      List<dynamic> whereArgs = [userId];

      if (startDate != null) {
        whereClause += ' AND createdAt >= ?';
        whereArgs.add(startDate.toIso8601String());
      }

      if (endDate != null) {
        whereClause += ' AND createdAt <= ?';
        whereArgs.add(endDate.toIso8601String());
      }

      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM sales WHERE $whereClause',
        whereArgs,
      );

      if (result.isNotEmpty && result.first['count'] != null) {
        return result.first['count'] as int;
      }

      return 0;
    } catch (e) {
      print('Error getting sales count: $e');
      return 0;
    }
  }

// Simple method to get current month sales count
  Future<int> getCurrentMonthSalesCount(int userId) async {
    try {
      final now = DateTime.now();
      final monthStart = DateTime(now.year, now.month, 1);
      return await getSalesCount(userId, startDate: monthStart);
    } catch (e) {
      print('Error getting current month sales: $e');
      return 0;
    }
  }
// Add to your DatabaseHelper class

// Get monthly sales data for current year
  Future<List<Map<String, dynamic>>> getMonthlySalesData(int userId) async {
    try {
      final db = await database;
      final now = DateTime.now();
      final currentYear = now.year;

      // Query to get monthly sales count and revenue
      final result = await db.rawQuery('''
      SELECT 
        strftime('%m', createdAt) as month,
        COUNT(*) as salesCount,
        SUM(finalAmount) as revenue
      FROM sales 
      WHERE userId = ? 
        AND strftime('%Y', createdAt) = ?
        AND status IN ('completed', 'Completed')
      GROUP BY strftime('%m', createdAt)
      ORDER BY month ASC
    ''', [userId, currentYear.toString()]);

      // Create data for all 12 months
      final monthlyData = <Map<String, dynamic>>[];

      for (int month = 1; month <= 12; month++) {
        final monthStr = month.toString().padLeft(2, '0');
        final monthData = result.firstWhere(
              (item) => item['month'] == monthStr,
          orElse: () => {'month': monthStr, 'salesCount': 0, 'revenue': 0},
        );

        monthlyData.add({
          'month': month,
          'monthName': _getMonthName(month),
          'salesCount': monthData['salesCount'] as int? ?? 0,
          'revenue': (monthData['revenue'] as num?)?.toDouble() ?? 0.0,
        });
      }

      return monthlyData;
    } catch (e) {
      print('Error getting monthly sales data: $e');
      return [];
    }
  }

// Get month name helper
  String _getMonthName(int month) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return months[month - 1];
  }

// Get current year vs last year comparison
  Future<Map<String, dynamic>> getYearlyComparison(int userId) async {
    try {
      final db = await database;
      final now = DateTime.now();
      final currentYear = now.year;
      final lastYear = currentYear - 1;

      // Current year total
      final currentYearResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as salesCount,
        SUM(finalAmount) as revenue
      FROM sales 
      WHERE userId = ? 
        AND strftime('%Y', createdAt) = ?
        AND status IN ('completed', 'Completed')
    ''', [userId, currentYear.toString()]);

      // Last year total
      final lastYearResult = await db.rawQuery('''
      SELECT 
        COUNT(*) as salesCount,
        SUM(finalAmount) as revenue
      FROM sales 
      WHERE userId = ? 
        AND strftime('%Y', createdAt) = ?
        AND status IN ('completed', 'Completed')
    ''', [userId, lastYear.toString()]);

      final currentYearData = currentYearResult.isNotEmpty ? currentYearResult.first : {};
      final lastYearData = lastYearResult.isNotEmpty ? lastYearResult.first : {};

      final currentRevenue = (currentYearData['revenue'] as num?)?.toDouble() ?? 0.0;
      final lastRevenue = (lastYearData['revenue'] as num?)?.toDouble() ?? 0.0;
      final currentSales = (currentYearData['salesCount'] as int?) ?? 0;
      final lastSales = (lastYearData['salesCount'] as int?) ?? 0;

      // Calculate growth percentages
      final revenueGrowth = lastRevenue > 0
          ? ((currentRevenue - lastRevenue) / lastRevenue * 100)
          : (currentRevenue > 0 ? 100.0 : 0.0);

      final salesGrowth = lastSales > 0
          ? ((currentSales - lastSales) / lastSales * 100)
          : (currentSales > 0 ? 100.0 : 0.0);

      return {
        'currentYear': {
          'revenue': currentRevenue,
          'sales': currentSales,
        },
        'lastYear': {
          'revenue': lastRevenue,
          'sales': lastSales,
        },
        'revenueGrowth': revenueGrowth,
        'salesGrowth': salesGrowth,
        'currentYearLabel': currentYear.toString(),
        'lastYearLabel': lastYear.toString(),
      };
    } catch (e) {
      print('Error getting yearly comparison: $e');
      return {};
    }
  }
// Get sales statistics
// Add to DatabaseHelper class

// 1. Customer Growth (percentage change in new customers this month vs last month)
  Future<Map<String, dynamic>> getCustomerGrowthMetrics(int userId) async {
    try {
      final db = await database;
      final now = DateTime.now();

      // Current month
      final currentMonthStart = DateTime(now.year, now.month, 1);
      final currentMonthEnd = DateTime(now.year, now.month + 1, 0, 23, 59, 59);

      // Previous month
      final lastMonthStart = DateTime(now.year, now.month - 1, 1);
      final lastMonthEnd = DateTime(now.year, now.month, 0, 23, 59, 59);

      // Current month new leads/customers
      final currentMonthResult = await db.rawQuery('''
      SELECT COUNT(*) as count FROM leads 
      WHERE userId = ? AND createdAt BETWEEN ? AND ?
    ''', [userId, currentMonthStart.toIso8601String(), currentMonthEnd.toIso8601String()]);

      // Previous month new leads/customers
      final lastMonthResult = await db.rawQuery('''
      SELECT COUNT(*) as count FROM leads 
      WHERE userId = ? AND createdAt BETWEEN ? AND ?
    ''', [userId, lastMonthStart.toIso8601String(), lastMonthEnd.toIso8601String()]);

      final currentMonthCount = currentMonthResult.isNotEmpty
          ? (currentMonthResult.first['count'] as int?) ?? 0
          : 0;

      final lastMonthCount = lastMonthResult.isNotEmpty
          ? (lastMonthResult.first['count'] as int?) ?? 0
          : 0;

      // Calculate growth percentage
      double growthPercentage = 0.0;
      if (lastMonthCount > 0) {
        growthPercentage = ((currentMonthCount - lastMonthCount) / lastMonthCount * 100);
      } else if (currentMonthCount > 0) {
        growthPercentage = 100.0; // First month with customers
      }

      return {
        'growthPercentage': growthPercentage,
        'currentMonthCount': currentMonthCount,
        'lastMonthCount': lastMonthCount,
      };
    } catch (e) {
      print('Error getting customer growth: $e');
      return {'growthPercentage': 0.0, 'currentMonthCount': 0, 'lastMonthCount': 0};
    }
  }

// 2. Average Order Value
  Future<double> getAverageOrderValue(int userId) async {
    try {
      final db = await database;

      final result = await db.rawQuery('''
      SELECT 
        AVG(finalAmount) as avgValue,
        COUNT(*) as orderCount
      FROM sales 
      WHERE userId = ? AND status IN ('completed', 'Completed')
    ''', [userId]);

      if (result.isNotEmpty && result.first['avgValue'] != null) {
        return (result.first['avgValue'] as num).toDouble();
      }

      return 0.0;
    } catch (e) {
      print('Error getting average order value: $e');
      return 0.0;
    }
  }

// 3. Sales/Revenue Metrics (for retention rate approximation)
  Future<Map<String, dynamic>> getSalesMetrics(int userId) async {
    try {
      final db = await database;
      final now = DateTime.now();

      // Last 30 days
      final thirtyDaysAgo = now.subtract(const Duration(days: 30));

      // Total completed sales in last 30 days
      final recentSalesResult = await db.rawQuery('''
      SELECT COUNT(DISTINCT customerId) as uniqueCustomers,
             COUNT(*) as totalSales,
             SUM(finalAmount) as totalRevenue
      FROM sales 
      WHERE userId = ? 
        AND status IN ('completed', 'Completed')
        AND createdAt >= ?
    ''', [userId, thirtyDaysAgo.toIso8601String()]);

      // Previous 30 days (31-60 days ago)
      final sixtyDaysAgo = now.subtract(const Duration(days: 60));

      final previousSalesResult = await db.rawQuery('''
      SELECT COUNT(DISTINCT customerId) as uniqueCustomers
      FROM sales 
      WHERE userId = ? 
        AND status IN ('completed', 'Completed')
        AND createdAt BETWEEN ? AND ?
    ''', [
        userId,
        sixtyDaysAgo.toIso8601String(),
        thirtyDaysAgo.toIso8601String()
      ]);

      final recentData = recentSalesResult.isNotEmpty ? recentSalesResult.first : {};
      final previousData = previousSalesResult.isNotEmpty ? previousSalesResult.first : {};

      final recentCustomers = (recentData['uniqueCustomers'] as int?) ?? 0;
      final previousCustomers = (previousData['uniqueCustomers'] as int?) ?? 0;
      final totalSales = (recentData['totalSales'] as int?) ?? 0;
      final totalRevenue = (recentData['totalRevenue'] as num?)?.toDouble() ?? 0.0;

      // Calculate retention rate approximation
      double retentionRate = 0.0;
      if (previousCustomers > 0) {
        // Simplified: percentage of previous customers who made purchases again
        retentionRate = (recentCustomers / previousCustomers * 100);
        // Cap at 100%
        retentionRate = retentionRate > 100 ? 100 : retentionRate;
      }

      // Calculate churn rate (inverse of retention)
      double churnRate = previousCustomers > 0
          ? ((previousCustomers - recentCustomers) / previousCustomers * 100)
          : 0.0;

      // Ensure churn rate is not negative
      churnRate = churnRate < 0 ? 0.0 : churnRate;

      return {
        'retentionRate': retentionRate,
        'churnRate': churnRate,
        'recentCustomers': recentCustomers,
        'previousCustomers': previousCustomers,
        'totalSales': totalSales,
        'totalRevenue': totalRevenue,
      };
    } catch (e) {
      print('Error getting sales metrics: $e');
      return {
        'retentionRate': 0.0,
        'churnRate': 0.0,
        'recentCustomers': 0,
        'previousCustomers': 0,
        'totalSales': 0,
        'totalRevenue': 0.0,
      };
    }
  }
// Add this to your DatabaseHelper class
  Future<List<Map<String, dynamic>>> getSalesByLeadId(int userId, int leadId) async {
    try {
      final db = await database;

      // Get sales for this specific lead/customer
      final sales = await db.query(
        'sales',
        where: 'userId = ? AND customerId = ?',
        whereArgs: [userId, leadId],
        orderBy: 'createdAt DESC',
      );

      // Get items for each sale
      for (var sale in sales) {
        final items = await db.query(
          'sale_items',
          where: 'saleId = ?',
          whereArgs: [sale['id']],
        );
        sale['items'] = items;
      }

      return sales;
    } catch (e) {
      print('Error getting sales by lead: $e');
      return [];
    }
  }

// Or a simpler version if you just need basic info
  Future<List<Map<String, dynamic>>> getLeadTransactions(int userId, int leadId) async {
    try {
      final db = await database;

      return await db.rawQuery('''
      SELECT 
        s.id,
        s.saleNumber,
        s.finalAmount,
        s.paymentMethod,
        s.status,
        s.createdAt,
        COUNT(si.id) as itemCount,
        GROUP_CONCAT(si.productName) as products
      FROM sales s
      LEFT JOIN sale_items si ON s.id = si.saleId
      WHERE s.userId = ? AND s.customerId = ?
      GROUP BY s.id
      ORDER BY s.createdAt DESC
      LIMIT 20
    ''', [userId, leadId]);
    } catch (e) {
      print('Error getting lead transactions: $e');
      return [];
    }
  }

// Get customer growth trend data

// Get customer segments (using LEADS instead of customers)
  Future<Map<String, dynamic>> getCustomerSegments(int userId) async {
    final db = await database;

    // Get total sales amount per LEAD (not customer)
    final result = await db.rawQuery('''
    SELECT 
      l.id,
      l.name,
      COALESCE(SUM(s.finalAmount), 0) as totalSpent
    FROM leads l
    LEFT JOIN sales s ON l.id = s.customerId AND s.userId = ?
    WHERE l.userId = ?
    GROUP BY l.id, l.name
    ORDER BY totalSpent DESC
  ''', [userId, userId]);

    if (result.isEmpty) {
      return {
        'highValue': 0,
        'mediumValue': 0,
        'lowValue': 0,
        'total': 0,
        'highValuePercentage': 0.0,
        'mediumValuePercentage': 0.0,
        'lowValuePercentage': 0.0,
      };
    }

    // Calculate total spent for all leads
    final totalSpentList = result.map((row) => (row['totalSpent'] as num).toDouble()).toList();
    final totalSpent = totalSpentList.fold(0.0, (sum, amount) => sum + amount);

    // Segment leads based on spending
    int highValue = 0;
    int mediumValue = 0;
    int lowValue = 0;

    if (totalSpent > 0) {
      for (var amount in totalSpentList) {
        final percentage = (amount / totalSpent) * 100;

        if (percentage >= 10) {
          highValue++;
        } else if (percentage >= 5) {
          mediumValue++;
        } else {
          lowValue++;
        }
      }
    }

    final totalLeads = result.length;

    return {
      'highValue': highValue,
      'mediumValue': mediumValue,
      'lowValue': lowValue,
      'total': totalLeads,
      'highValuePercentage': totalLeads > 0 ? (highValue / totalLeads) * 100 : 0,
      'mediumValuePercentage': totalLeads > 0 ? (mediumValue / totalLeads) * 100 : 0,
      'lowValuePercentage': totalLeads > 0 ? (lowValue / totalLeads) * 100 : 0,
    };
  }

// Get top customers (using LEADS instead of customers)
  Future<List<Map<String, dynamic>>> getTopCustomers(int userId, {int limit = 5}) async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT 
      l.id,
      l.name,
      l.email,
      COUNT(s.id) as orderCount,
      COALESCE(SUM(s.finalAmount), 0) as totalSpent,
      MAX(s.createdAt) as lastPurchase
    FROM leads l
    LEFT JOIN sales s ON l.id = s.customerId AND s.userId = ?
    WHERE l.userId = ?
    GROUP BY l.id, l.name, l.email
    ORDER BY totalSpent DESC
    LIMIT ?
  ''', [userId, userId, limit]);

    return result.map((row) => {
      'id': row['id'],
      'name': row['name'] ?? 'Unknown Lead',
      'email': row['email'],
      'orderCount': row['orderCount'] ?? 0,
      'totalSpent': (row['totalSpent'] as num?)?.toDouble() ?? 0.0,
      'lastPurchase': row['lastPurchase'],
    }).toList();
  }

// Also update getCustomerGrowthTrend to use LEADS
  Future<List<Map<String, dynamic>>> getCustomerGrowthTrend(int userId, int months) async {
    final db = await database;
    final result = <Map<String, dynamic>>[];

    final now = DateTime.now();

    for (int i = months - 1; i >= 0; i--) {
      final monthDate = DateTime(now.year, now.month - i, 1);
      final monthStart = DateTime(monthDate.year, monthDate.month, 1);
      final monthEnd = DateTime(monthDate.year, monthDate.month + 1, 0, 23, 59, 59);

      // Count LEADS created in this month
      final countResult = await db.rawQuery('''
      SELECT COUNT(*) as count FROM leads 
      WHERE userId = ? AND createdAt BETWEEN ? AND ?
    ''', [userId, monthStart.toIso8601String(), monthEnd.toIso8601String()]);

      final count = countResult.isNotEmpty
          ? (countResult.first['count'] as int?) ?? 0
          : 0;

      result.add({
        'month': monthDate,
        'monthName': _getMonthName(monthDate.month),
        'customerCount': count,
      });
    }

    return result;
  }


// Get sales by status
  Future<Map<String, dynamic>> getSalesByStatus(int userId) async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT 
      status,
      COUNT(*) as count,
      SUM(finalAmount) as amount
    FROM sales 
    WHERE userId = ?
    GROUP BY status
  ''', [userId]);

    // Initialize with zeros
    final Map<String, dynamic> statusData = {
      'completed': {'count': 0, 'amount': 0.0},
      'pending': {'count': 0, 'amount': 0.0},
      'cancelled': {'count': 0, 'amount': 0.0},
    };

    for (var row in result) {
      final status = (row['status'] as String?)?.toLowerCase() ?? 'completed';
      final count = row['count'] as int? ?? 0;
      final amount = (row['amount'] as num?)?.toDouble() ?? 0.0;

      statusData[status] = {'count': count, 'amount': amount};
    }

    return statusData;
  }

  // ======================
// CUSTOMER ACTIVITY/INTERACTION METHODS
// ======================

// Add a new interaction/activity for a lead
  Future<int> addCustomerActivity({
    required int leadId,
    required int userId,
    required String type, // call, followup, order, loan, payment, meeting, note
    required String description,
    double? amount,
    DateTime? followUpDate,
    int? duration, // in minutes
  }) async {
    final db = await database;

    return await db.insert('interactions', {
      'leadId': leadId,
      'userId': userId,
      'type': type,
      'notes': description,
      'amount': amount,
      'date': DateTime.now().toIso8601String(),
      'duration': duration,
      'followUpDate': followUpDate?.toIso8601String(),
    });
  }

// Get all activities for a specific lead
  Future<List<Map<String, dynamic>>> getLeadActivities(int userId, int leadId) async {
    final db = await database;

    return await db.rawQuery('''
    SELECT 
      i.*,
      l.name as leadName,
      l.email as leadEmail,
      l.company as company
    FROM interactions i
    LEFT JOIN leads l ON i.leadId = l.id
    WHERE i.userId = ? AND i.leadId = ?
    ORDER BY i.date DESC
    LIMIT 50
  ''', [userId, leadId]);
  }

// Get recent activities for all leads
  Future<List<Map<String, dynamic>>> getRecentActivities(int userId, {int limit = 20}) async {
    final db = await database;

    return await db.rawQuery('''
    SELECT 
      i.*,
      l.name as leadName,
      l.email as leadEmail,
      l.company as company
    FROM interactions i
    LEFT JOIN leads l ON i.leadId = l.id
    WHERE i.userId = ?
    ORDER BY i.date DESC
    LIMIT ?
  ''', [userId, limit]);
  }

// Calculate loan balance for a lead
  Future<double> getLoanBalance(int userId, int leadId) async {
    final db = await database;

    // Sum of all loan amounts
    final loansResult = await db.rawQuery('''
    SELECT COALESCE(SUM(amount), 0) as totalLoans
    FROM interactions 
    WHERE userId = ? AND leadId = ? AND type = 'loan'
  ''', [userId, leadId]);

    // Sum of all payment amounts
    final paymentsResult = await db.rawQuery('''
    SELECT COALESCE(SUM(amount), 0) as totalPayments
    FROM interactions 
    WHERE userId = ? AND leadId = ? AND type = 'payment'
  ''', [userId, leadId]);

    final totalLoans = loansResult.isNotEmpty ? (loansResult.first['totalLoans'] as num?)?.toDouble() ?? 0.0 : 0.0;
    final totalPayments = paymentsResult.isNotEmpty ? (paymentsResult.first['totalPayments'] as num?)?.toDouble() ?? 0.0 : 0.0;

    return totalLoans - totalPayments;
  }

// Get upcoming follow-ups
  Future<List<Map<String, dynamic>>> getUpcomingFollowUps(int userId) async {
    final db = await database;
    final now = DateTime.now().toIso8601String();

    return await db.rawQuery('''
    SELECT 
      i.*,
      l.name as leadName,
      l.phone as leadPhone,
      l.email as leadEmail
    FROM interactions i
    LEFT JOIN leads l ON i.leadId = l.id
    WHERE i.userId = ? 
      AND i.followUpDate >= ?
      AND i.type IN ('call', 'followup', 'meeting')
    ORDER BY i.followUpDate ASC
    LIMIT 20
  ''', [userId, now]);
  }

// Get activity statistics
  Future<Map<String, dynamic>> getActivityStats(int userId, int leadId) async {
    final db = await database;

    final result = await db.rawQuery('''
    SELECT 
      type,
      COUNT(*) as count,
      MAX(date) as lastActivity
    FROM interactions 
    WHERE userId = ? AND leadId = ?
    GROUP BY type
    ORDER BY count DESC
  ''', [userId, leadId]);

    final Map<String, dynamic> stats = {
      'totalActivities': 0,
      'lastActivity': null,
      'byType': {},
    };

    int total = 0;
    DateTime? lastActivity;

    for (var row in result) {
      final type = row['type'] as String;
      final count = row['count'] as int;
      final last = row['lastActivity'] as String?;

      stats['byType'][type] = count;
      total += count;

      if (last != null) {
        final date = DateTime.parse(last);
        if (lastActivity == null || date.isAfter(lastActivity)) {
          lastActivity = date;
        }
      }
    }

    stats['totalActivities'] = total;
    stats['lastActivity'] = lastActivity?.toIso8601String();

    return stats;
  }
  // In DatabaseHelper class
  Future<List<Map<String, dynamic>>> getAllFollowUpInteractions(int userId) async {
    try {
      final db = await database;
      return await db.query(
        'interactions',
        where: 'userId = ? AND followUpDate IS NOT NULL',
        whereArgs: [userId],
        orderBy: 'followUpDate ASC',
      );
    } catch (e) {
      print('Error getting follow-up interactions: $e');
      return [];
    }
  }
  Future<List<Map<String, dynamic>>> getInteractionsByUserId(int userId) async {
    try {
      final db = await database;
      return await db.query(
        'interactions',
        where: 'userId = ?',
        whereArgs: [userId],
        orderBy: 'date DESC',
      );
    } catch (e) {
      print('Error getting interactions by user id: $e');
      return [];
    }
  }
  Future<Lead?> getLeadByIdFollowup(int leadId) async {
    try {
      final db = await database;
      final result = await db.query(
        'leads',
        where: 'id = ?',
        whereArgs: [leadId],
      );

      if (result.isNotEmpty) {
        return Lead.fromMap(result.first);
      }
      return null;
    } catch (e) {
      print('Error getting lead by id: $e');
      return null;
    }
  }

}

// ======================
// LEAD MODEL CLASS
// ======================
class Lead {
  int? id;
  final int userId;
  final String name;
  final String email;
  final String? phone;
  final String company;
  final double score;
  final String status;
  final String? notes;
  final String? source;
  final String interestLevel;
  final double? budget;
  final String? timeline;
  final DateTime createdAt;
  final DateTime? updatedAt;

  Lead({
    this.id,
    required this.userId,
    required this.name,
    required this.email,
    this.phone,
    required this.company,
    this.score = 5.0,
    this.status = 'new',
    this.notes,
    this.source,
    this.interestLevel = 'medium',
    this.budget,
    this.timeline,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert a Lead into a Map
  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'userId': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'company': company,
      'score': score,
      'status': status,
      'notes': notes,
      'source': source,
      'interestLevel': interestLevel,
      'budget': budget,
      'timeline': timeline,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  // Create a Lead from a Map
  factory Lead.fromMap(Map<String, dynamic> map) {
    return Lead(
      id: map['id'] as int?,
      userId: map['userId'] as int,
      name: map['name'] as String,
      email: map['email'] as String,
      phone: map['phone'] as String?,
      company: map['company'] as String,
      score: map['score'] as double,
      status: map['status'] as String,
      notes: map['notes'] as String?,
      source: map['source'] as String?,
      interestLevel: map['interestLevel'] as String,
      budget: map['budget'] as double?,
      timeline: map['timeline'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }

  // Create a copy of the lead with updated values
  Lead copyWith({
    int? id,
    int? userId,
    String? name,
    String? email,
    String? phone,
    String? company,
    double? score,
    String? status,
    String? notes,
    String? source,
    String? interestLevel,
    double? budget,
    String? timeline,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Lead(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      company: company ?? this.company,
      score: score ?? this.score,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      source: source ?? this.source,
      interestLevel: interestLevel ?? this.interestLevel,
      budget: budget ?? this.budget,
      timeline: timeline ?? this.timeline,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

}