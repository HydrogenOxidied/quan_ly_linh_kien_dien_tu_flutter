import 'package:flutter/material.dart';
import '../model/product_model.dart';
import '../service/database_helper.dart';

class InventoryProvider extends ChangeNotifier {
  //danh sách dữ liệu (private để bảo vệ)
  List<Product> _products = [];
  bool _isLoading = false;

  //getter để UI lấy dữ liệu
  List<Product> get products => _products;
  bool get isLoading => _isLoading;

  Future<void> fetchInventory() async {
    _isLoading = true;
    notifyListeners(); //Bao cho hien spinner loading
    
    _products = await DatabaseHelper.instance.readAllProducts();
   
    _isLoading = false;
    notifyListeners(); //Bao cho screen ve lai danh sach
  }

  Future<bool> addProduct(Product product, String brandName) async {
    // 1. Lưu xuống DB, lấy về ID thực tế
    final newId = await DatabaseHelper.instance.insertProduct(product);
  
    // 2. Tạo một đối tượng mới có ID xịn từ DB
    final productWithId = Product(
      id: newId, // Gán ID vừa nhận được vào đây
      iconCode: product.iconCode,
      brandId: product.brandId,
      brandName: brandName,
      name: product.name,
      serialNumber: product.serialNumber,
      price: product.price,
    );

    // 3. Thêm vào danh sách hiển thị
    _products.add(productWithId);
    notifyListeners();
    return true;
  }

  Future<bool> updateProduct(Product product) async {
    try {
      //cap nhat duoi database
      await DatabaseHelper.instance.updateProduct(product);

      //Cap nhat tren danh sach hien thi
      final index = _products.indexWhere((p) => p.id == product.id);
      if(index != -1) {
        _products[index] = product;
        notifyListeners();
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> removeProduct(int id) async {
    try {
      //Xoa san pham trong database
      await DatabaseHelper.instance.deleteProduct(id);
      _products.removeWhere((p) => p.id == id); //Xoa san pham trong danh sach
      notifyListeners(); //Bao cho screen ve lai danh sach
      return true;
    } catch (e) {
      print("Lỗi xóa sản phẩm: $e");
      return false;
    }
  }

  double get totalValue {
    return _products.fold(0, (sum, item) => sum + item.price);
  } 
}
