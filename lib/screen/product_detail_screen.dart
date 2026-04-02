import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/inventory_provider.dart';
import '../model/product_model.dart';
import 'package:intl/intl.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa linh kiện ${product.name} này khỏi kho?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), //Huy bo
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async { 
              //goi ham xoa tu Provider
              await context.read<InventoryProvider>().removeProduct(product.id!);
              if(context.mounted) {
                Navigator.pop(ctx); //Dong dialog
                Navigator.pop(context); //Quay lai danh sach chinh
              }
            },
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override 
  Widget build(BuildContext context) {
    //Format cho don vi tien te viet nam
    final vnCurrency = NumberFormat.currency(locale: 'vi_VN', symbol: 'vnd');
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // Handle edit action
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever, color: Colors.redAccent,),
            onPressed: () => _confirmDelete(context),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tên linh kiện: ${product.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('Số serial: ${product.serialNumber}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text('Hãng sản xuất: ${product.brandName ?? 'Không rõ'}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 10),
            Text('Giá bán: ${vnCurrency.format(product.price)} đ', style: const TextStyle(fontSize: 16, color: Colors.green)),
          ],
        ),
      ),
    );
  }

}