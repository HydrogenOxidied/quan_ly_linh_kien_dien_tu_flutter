import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/inventory_provider.dart';
import 'add_product_screen.dart';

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
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddProductScreen()),
          );
        },
        label: const Text('Nhập hàng'),
        icon: const Icon(Icons.add),
      )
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
          SizedBox(height: 16),
          Text('Chua co san pham nao trong kho', style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }
  //giao dien hien thi danh sach dang list 
  Widget _buildProductList(InventoryProvider provider) {
    return ListView.separated(
      padding: const EdgeInsets.all(12),
      itemCount: provider.products.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final product = provider.products[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            contentPadding: const EdgeInsets.all(8),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.memory, color: Colors.blue),
            ),
            title: Text(product.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Hãng : ${product.brandName ?? 'N/A'}', style: const TextStyle(color: Colors.blueGrey)),
                Text('SN: ${product.serialNumber}', style: const TextStyle(fontStyle: FontStyle.italic)),
              ],
            ),
            trailing: Text(
              '${product.price.toStringAsFixed(0)} đ',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.green
              ),
            ),
            onTap: () {
              //Xem chi tiet san pham, hoac sua san pham

            },
          ),
        );
      },
    );
  }
}
