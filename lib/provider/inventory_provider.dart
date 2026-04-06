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
    
    try {
      _products = await DatabaseHelper.instance.readAllProducts();
    } catch (e) {
      debugPrint("Lỗi tải kho hang: $e");
    } finally {
      //Tat loading du thanh cong load hay khong
      _isLoading = false;
      notifyListeners();
    }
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
      quantity: product.quantity,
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
      final result = await DatabaseHelper.instance.updateProduct(product);

      //Cap nhat tren danh sach hien thi
      if(result > 0) {
        // Sau khi DB update xong, gọi ngay fetchInventory 
      // để cập nhật lại danh sách có kèm Brand Name mới
        await fetchInventory(); 
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Lỗi update: $e");
      return false;
    }
  }

  Future<bool> updateQuantityOnly(Product product, int newQuantity) async {
    try {
      //cap nhat duoi database
      final result = await DatabaseHelper.instance.updateProductQuantity(product, newQuantity);

      //cap nhat ui
      if(result > 0) {
      // Sau khi DB update xong, gọi ngay fetchInventory 
      // để cập nhật lại danh sách có kèm Brand Name mới
        await fetchInventory(); 
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Lỗi update: $e");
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
      debugPrint("Lỗi xóa sản phẩm: $e");
      return false;
    }
  }

  double get totalValue {
    return _products.fold(0, (sum, item) => sum + item.price);
  } 

  String _searchQuery = ''; //de mac dinh khong tim kiem

  void setSearchQuery (String query) {
    _searchQuery = query;
    notifyListeners(); //thong bao UI da ve lai danh sach loc
  }

  List<Product> get filteredProducts {
    if(_searchQuery.isEmpty) return _products;

    return _products.where((p) {
      final nameMatch = p.name.toLowerCase().contains(_searchQuery.toLowerCase());
      final brandMatch = (p.brandName ?? '').toLowerCase().contains(_searchQuery.toLowerCase());
      return nameMatch || brandMatch;
    }).toList();
  }
}
