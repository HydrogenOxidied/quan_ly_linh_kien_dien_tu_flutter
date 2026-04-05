import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/screen/product_by_brand_screen.dart';
import '../provider/brand_provider.dart';
import '../provider/inventory_provider.dart';

class BrandScreen extends StatelessWidget {
  const BrandScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //Goi load du lieu khi man hinh hien thi
    Future.microtask(() {
      if(!context.mounted) return;

      context.read<BrandProvider>().loadBrands();
    });
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản lý Thương hiệu'),
      ),
      body: Consumer<BrandProvider>(
        builder: (context, brandProvider, child) {
          if(brandProvider.brands.isEmpty){
            Icon(Icons.add_business_outlined, size: 80, color: Colors.grey);
            SizedBox(height: 16);
            return const Center(child: Text('Chưa có thương hiệu nào'));
          }

          return GridView.builder(
            padding: const EdgeInsets.all(10),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, //chia 2 cot
              childAspectRatio: 1.2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: brandProvider.brands.length,
            itemBuilder: (context, index) {
              final brand = brandProvider.brands[index];
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductByBrandScreen(brand: brand),
                    ),
                  );
                },
                child: Card(
                  elevation: 3,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        backgroundColor: Colors.blue.shade100,
                        child: Text(
                        brand.name[0].toUpperCase()),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        brand.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ), 
                      //Dem so luong linh kien thuoc hang nay va hien thi ben canh
                      const SizedBox(height: 5),
                      Text(
                        '${context.watch<InventoryProvider>().products.where((p) => p.brandId == brand.id).length} sản phẩm',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "btn_brands",
        onPressed: () => _showAddBrandDialog(context),
        child:  const Icon(Icons.add_business)
      ),
    );
  }

  void _showAddBrandDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Thêm hãng mới'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Tên hãng(VD: ASUS, MSI, Gigabyte...)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () {
              final name = controller.text.trim();
              if(name.isNotEmpty){
                context.read<BrandProvider>().addBrand(name);
                Navigator.pop(context);
              }
            },
            child: const Text('Thêm'),
          ),
        ],
      )
    );
  }
}