import 'package:flutter/material.dart';
import '../model/brand_model.dart';
import '../service/database_helper.dart';

class BrandProvider with ChangeNotifier {
  List<Brand> _brands = [];

  List<Brand> get brands => _brands;

  Future<void> loadBrands() async {
    // Giả sử bạn có một phương thức để lấy danh sách thương hiệu từ cơ sở dữ liệu hoặc API
    _brands = await DatabaseHelper.instance.readAllBrands(); // Lấy danh sách thương hiệu từ database 
    notifyListeners(); // Thông báo cho UI cập nhật khi dữ liệu thay đổi
  }

  Future<void> addBrand(String name) async {
    // Giả sử bạn có một phương thức để thêm thương hiệu vào cơ sở dữ liệu hoặc API
    await DatabaseHelper.instance.createBrand(Brand(name: name)); // Thêm thương hiệu vào database
    await loadBrands(); // Tải lại danh sách thương hiệu sau khi thêm mới
  }
}

