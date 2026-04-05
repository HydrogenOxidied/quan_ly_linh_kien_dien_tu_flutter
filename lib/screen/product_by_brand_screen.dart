import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/model/brand_model.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/provider/inventory_provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/widget/product_tile.dart';

class ProductByBrandScreen extends StatelessWidget {
  final Brand brand;
  
  const ProductByBrandScreen({super.key,required this.brand});

  @override
  Widget build(BuildContext context) {
    //Lay danh sach san pham tu provider va loc tai day 
    final allProducts = context.watch<InventoryProvider>().products;
    final filterProducts = allProducts.where((p) => p.brandId == brand.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text('Linh kiện của ${brand.name}'),
      ),
      body: filterProducts.isEmpty
        ? const Center(child: Text('Không có sản phẩm nào thuộc hãng này trong kho.'))
        : ListView.builder(
            itemCount: filterProducts.length,
            itemBuilder: (context, index) {
              final product = filterProducts[index];
              return ProductTile(
                product: product,
              );
            },
          ),
    );
  }
}