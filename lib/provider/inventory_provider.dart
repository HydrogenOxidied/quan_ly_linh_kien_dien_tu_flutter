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

  Future<bool> addProduct(Product product) async {
    //Kiem tra xem serial number da ton tai chua
    bool exists = _products.any((p) => p.serialNumber == product.serialNumber);
    if (exists) return false; //Tra ve false neu da ton tai

    await DatabaseHelper.instance.createProduct(product);
    await fetchInventory(); //Tai lai danh sach sau khi them
    return true; //Tra ve true neu them thanh cong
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
