import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/model/brand_model.dart';
import '../model/product_model.dart';
import '../provider/brand_provider.dart';
import '../provider/inventory_provider.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  //Cac controller de lay du lieu tu o nhap
  final _nameController = TextEditingController();
  final _snController = TextEditingController();
  final _priceController = TextEditingController();

  int? _selectedBrandId; //Luu ID thuong hieu duoc chon

  @override
  void initState() {
    super.initState();
    //Load danh sach thuong hieu de hien thi trong dropdown
    Future.microtask(() => context.read<BrandProvider>().loadBrands());
  }

  void _saveForm() async {
    if(_formKey.currentState!.validate() && _selectedBrandId != null) {
      final newProduct = Product(
        brandId: _selectedBrandId!,
        name: _nameController.text,
        serialNumber: _snController.text,
        price: double.parse(_priceController.text),
      );

      //Goi provider ra de luu san pham moi vao SQLite
      final success = await context.read<InventoryProvider>().addProduct(newProduct);
      if(success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thêm sản phẩm thành công!'))
        );
        Navigator.pop(context); //Quay lai
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    final brandProvider = context.watch<BrandProvider>();

    return Scaffold(
      appBar: AppBar(title: Text("Thêm Linh Kiện Mới")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              //1.Dropdown de chon thuong hieu
              DropdownButtonFormField<int>(
                decoration: const InputDecoration(labelText: 'Chọn Hãng'),
                items: brandProvider.brands.map((Brand) {
                  return DropdownMenuItem(value: Brand.id, child: Text(Brand.name));
                }).toList(),
                onChanged: (val) => setState(() => _selectedBrandId = val),
                validator: (val) => val == null ? 'Vui lòng chọn Hãng' : null,
              ),
              SizedBox(height: 15),
              //2. O nhap ten san pham
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên Linh Kiện'),
                validator: (val) => val!.isEmpty ? 'Không được để trống' : null,
              ),
              SizedBox(height: 15),
              //3. O nhap serial number
              TextFormField(
                controller: _snController,
                decoration: const InputDecoration(labelText: 'Số Serial (S/N)'),
                validator: (val) => val!.isEmpty ? 'Bắt buộc phải có Serial' : null,
              ),
              SizedBox(height: 15),
              //4. O nhap gia
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Giá nhập (VNĐ)'),
                keyboardType: TextInputType.number,
                validator: (val) => val!.isEmpty ? 'Vui lòng nhập giá' : null,
              ),

              const SizedBox(height: 30),

              //Nut luu san pham moi
              ElevatedButton(
                onPressed: _saveForm,
                style: ElevatedButton.styleFrom(minimumSize: const Size(double.infinity, 50)),
                child: const Text('Lưu vào kho', style: TextStyle(fontSize: 18)),
              )
            ],
          )
        ),
      ),
    );
  }
}
