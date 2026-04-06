import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/provider/auth_provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/screen/product_form_screen.dart';
import '../provider/inventory_provider.dart';
import '../model/product_model.dart';
import 'package:intl/intl.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (alrtctx) => AlertDialog(
        title: const Text('Xác nhận xóa'),
        content: Text(
          'Bạn có chắc muốn xóa linh kiện ${product.name} này khỏi kho?',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), //Huy bo
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () async { 
      
              //Luu lai ten tren thong bao (vi khi xoa co the mat ten san pham)
              final String productName = product.name;

              //goi ham xoa tu Provider
              await context.read<InventoryProvider>().removeProduct(product.id!);

              //kiem tra mounted truoc khi dung context de tranh crash
              if(!context.mounted) return;

              //dong dialog (dung ctx)
              Navigator.pop(alrtctx);

              //hien Snackbar thong bao 
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Đã xóa $productName thành công!"),
                  backgroundColor: Colors.redAccent,
                  duration: const Duration(seconds: 2),
                  persist: false,
                ),
              );
              //quay lai man hinh chinh
              Navigator.pop(context);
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
    //Goi Authprovider de kiem ra role tai khoan
    final authProvider = context.watch<AuthProvider>();
    bool isAdmin = authProvider.isAdmin;

    
    //lang nghe su thay doi cua san pham nay trong danh sach cua provider
    return Consumer<InventoryProvider>(
      builder: (context, provider, child) {
        //tim lai san pham trong list bang id de lay du lieu moi nhat sau khi edit
        final currentProduct = provider.products.firstWhere(
          (p) => p.id == product.id,
          orElse: () => product,
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(currentProduct.name),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddProductScreen(
                        productToEdit: product,
                      )
                    )
                  );
                },
              ),
              if (isAdmin)
                IconButton(
                  icon: const Icon(Icons.delete_forever, color: Colors.redAccent,),
                  onPressed: () => _confirmDelete(context),
                ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      currentProduct.iconData,
                      size: 100,
                      color: Colors.blue,
                    ),
                  ),
                ),

                Text('Tên linh kiện: ${currentProduct.name}', style: Theme.of(context).textTheme.bodyLarge),
                const SizedBox(height: 10),
                Text('Số lượng: ${currentProduct.quantity}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 10),
                Text('Số serial: ${currentProduct.serialNumber}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 10),
                Text('Hãng sản xuất: ${currentProduct.brandName ?? 'Không rõ'}', style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 10),
                Text('Giá bán: ${vnCurrency.format(currentProduct.price)}', style: Theme.of(context).textTheme.labelLarge),
              ],
            ),
          ),
        );
      }
    );
  }
}