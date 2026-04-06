import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../model/product_model.dart';
import '../model/brand_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('computer_inventory.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      // Hỗ trợ khóa ngoại (Foreign Key) để ràng buộc Brand và Product
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE brands(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE
      )
    ''');

    await db.execute('''
      CREATE TABLE products(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        icon_code INTERGER NOT NULL DEFAULT 0xe3ef,
        brand_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        quantity INTEGER NOT NULL,
        serial_number TEXT NOT NULL,
        price REAL NOT NULL,
        FOREIGN KEY (brand_id) REFERENCES brands(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE Users (
        id TEXT PRIMARY KEY,
        username TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        fullName TEXT,
        role TEXT DEFAULT 'user'
      )
    ''');

  //tao san tai khoan admin
    await db.insert('Users', {
      'id': 'admin_001',
      'username': 'admin',
      'password': '1234', // Sau này nhớ thay bằng pass đã hash
      'email': 'admin@gmail.com',
      'fullName': 'Quản trị viên',
      'role': 'admin'
    });
  } 

  Future<int> createBrand(Brand brand) async {
    final db = await instance.database;
    return await db.insert('brands', {'name': brand.name});
  }

  Future<List<Brand>> readAllBrands() async {
    final db = await instance.database;
    final result = await db.query('brands', orderBy: 'name ASC');
    return result.map((json) => Brand(id: json['id'] as int, name: json['name'] as String)).toList();
  }

  //---<Product Methods>---
  Future<int> insertProduct(Product product) async {
    final db = await instance.database;
    //SQL se tu tao id va tra ve gia tri
    return await db.insert('products',product.toMap());
  }

  Future<int> updateProduct(Product product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      {
        'icon_code': product.iconCode,
        'brand_id': product.brandId,
        'name': product.name,
        'quantity': product.quantity,
        'serial_number': product.serialNumber,
        'price': product.price,
      },
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  Future<int> updateProductQuantity(Product product, int newQuantity) async {
    final db = await instance.database;

    return await db.update(
      'products',
      {
        'quantity': newQuantity
      },
      where: 'id = ?',
      whereArgs: [product.id],
    );
  }

  //Ham xoa product theo id
  Future<int> deleteProduct(int id) async {
    final db = await instance.database;
    return await db.delete('products', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Product>> readAllProducts() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT p.id, p.icon_code, p.brand_id, b.name AS brand_name, p.name, p.quantity, p.serial_number, p.price
      FROM products p
      LEFT JOIN brands b ON p.brand_id = b.id
      ORDER BY p.name ASC
    ''');

    return result.map((json) =>Product.fromMap(json)).toList();
  }

  Future<Product?> getProductsBySerialNumber(String sn) async {
    final db = await instance.database;
    final maps = await db.query(
      'products',
      where: 'serial_number = ?',
      whereArgs: [sn],
    );
    if(maps.isNotEmpty){
      return Product.fromMap(maps.first);
    } else {
      throw Exception('Sản phẩm với mã $sn không tồn tại');
    }
  }
}