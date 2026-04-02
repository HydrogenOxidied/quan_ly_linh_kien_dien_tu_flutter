import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/screen/brand_screen.dart';
import '../provider/brand_provider.dart';
import '../screen/product_detail_screen.dart';
import '../provider/inventory_provider.dart';
import 'add_product_screen.dart';
import '../widget/productTile.dart';
import 'product_detail_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    //Tu dong load du lieu tu sqlite khi mo man hinhs
    Future.microtask(() => context.read<InventoryProvider>().fetchInventory());
  }

  @override
  Widget build(BuildContext context) {
    //goi instance cua provider de lay du lieu va hien thi
    final inventoryProvider = context.watch<InventoryProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kho Linh kiện'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => inventoryProvider.fetchInventory(),
          )
        ],
      ),
      body: inventoryProvider.isLoading
        ? const Center(child: CircularProgressIndicator())
        : inventoryProvider.products.isEmpty
            ? _buildEmptyState()
            : _buildProductList(inventoryProvider),
      
      //nut them linh kien moi
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "btn_inventory",
        onPressed: () {
          final brandProvider = context.read<BrandProvider>();
  
          if (brandProvider.brands.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Bạn cần thêm Thương hiệu trước khi nhập hàng!'),
                backgroundColor: Colors.orangeAccent,
                action: SnackBarAction(
                  label: 'THÊM NGAY',
                  textColor: Colors.white,
                  onPressed: () {
                    //Dua sang man hinh them Hang neu chua co hang nao trong he thong
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const brandScreen()),
                    );
                  },
                ), 
              ),
            );
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AddProductScreen()),
            );
          }
        },
        label: const Text('Nhập hàng'),
        icon: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('Chưa có linh kiện nào trong kho', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }
  //giao dien hien thi danh sach dang list 
  Widget _buildProductList(InventoryProvider provider) {
    return ListView.builder(
      itemCount: provider.products.length,
      itemBuilder: (context, index) {
        return ProductTile(
          product: provider.products[index],
          onTap: () {
            //chuyen sang man hinh chi tiet khi bam vao 1 linh kien
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ProductDetailScreen(product: provider.products[index]),
              ),
            );
          },
        );  
      },
    );
  }
}
