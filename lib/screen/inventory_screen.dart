import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/provider/auth_provider.dart';
import '../screen/brand_screen.dart';
import '../widget/product_tile.dart';
import '../provider/brand_provider.dart';
import '../screen/product_detail_screen.dart';
import '../provider/inventory_provider.dart';
import 'product_form_screen.dart';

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
    Future.microtask(() {
      // Thêm dòng kiểm tra này ngay đầu callback
      if(!mounted) return;
      
      context.read<InventoryProvider>().fetchInventory();
    });
  }

  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    //dispose controller de tranh mem leak
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    //goi instance cua provider de lay du lieu va hien thi
    final inventoryProvider = context.watch<InventoryProvider>();
    //goi instance cuar authProvider de check role tai khoan
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: 
          const Text('Kho Linh kiện'),
          titleTextStyle: Theme.of(context).textTheme.displayLarge,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => inventoryProvider.fetchInventory(),
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                //Cap nhat filter ngay khi go
                inventoryProvider.setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: 
                  'Tìm kiếm linh kiện, Hãng...',
                  hintStyle: Theme.of(context).textTheme.labelMedium,
                prefixIcon: const Icon(Icons.search),
                //nut xoa nhanh noi dung tim kiem
                suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        inventoryProvider.setSearchQuery('');
                     },
                    )
                  : null,
                border: OutlineInputBorder(
                  borderSide: BorderSide(width: 10),
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                filled: true,
                fillColor: Colors.white12,
              ),
            ),
          ),
          Expanded(
            child: inventoryProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : inventoryProvider.filteredProducts.isEmpty
                  ? _buildEmptyState()
                  : _buildProductList(inventoryProvider),
          ),
        ],
      ),
      //nut them linh kien moi
      floatingActionButton: authProvider.isAdmin
        ? FloatingActionButton.extended(
            heroTag: "btn_inventory",
            onPressed: () {
            final brandProvider = context.read<BrandProvider>();

            if (brandProvider.brands.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Bạn cần thêm Thương hiệu trước khi nhập hàng!'),
                  backgroundColor: Colors.orangeAccent,
                  persist: false,
                  duration: Duration(seconds: 5),
                  action: SnackBarAction(
                    label: 'THÊM NGAY',
                    textColor: Colors.white,
                    onPressed: () {
                      //Dua sang man hinh them Hang neu chua co hang nao trong he thong
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const BrandScreen()),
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
          )
        : null,   
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 80, color: Color.fromARGB(255, 255, 255, 255)),
          SizedBox(height: 16),
          Text('Chưa có linh kiện nào trong kho', style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
  //giao dien hien thi danh sach dang list 
  Widget _buildProductList(InventoryProvider provider) {
    final filterList = provider.filteredProducts;

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: filterList.length,
      itemBuilder: (context, index) {
        return ProductTile(
          product: filterList[index],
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
