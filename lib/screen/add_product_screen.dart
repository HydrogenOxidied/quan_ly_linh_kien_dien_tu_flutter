import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
     
      // Tìm tên hãng từ danh sách brand đang hiển thị trên Dropdown
      final selectedBrand = context.read<BrandProvider>().brands
        .firstWhere((b) => b.id == _selectedBrandId);

      final newProduct = Product(
        iconCode: _selectedIconCode,
        brandId: _selectedBrandId!,
        name: _nameController.text,
        serialNumber: _snController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
      );

      //Goi provider ra de luu san pham moi vao SQLite
      final success = await context.read<InventoryProvider>().addProduct(newProduct, selectedBrand.name);
      
      if(success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Thêm sản phẩm thành công!'),
          backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        //Thong bao neu luu that bai (trung S/N hoac loi db)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Lỗi: Không thể lưu sản phẩm!")),
        );
      } else if (_selectedBrandId == null) {
        //Nhac nho tron hang
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Vui lòng chọn hãng linh kiện!")),
        );
      }
    }
  }

    int _selectedIconCode = Icons.settings_input_component.codePoint;
    static const List<Map<String, dynamic>> _iconOptions = [
      {'icon': Icons.settings_input_component, 'label': 'Linh kiện chung'},
      {'icon': Icons.memory, 'label': 'Bộ nhớ RAM'},
      {'icon': Icons.developer_board, 'label': 'Mainboard / CPU'},
      {'icon': Icons.sd_storage, 'label': 'Ổ cứng (SSD/HDD)'},
      {'icon': Icons.power, 'label': 'Nguồn (PSU)'},
      {'icon': Icons.monitor, 'label': 'Màn hình'},
      {'icon': Icons.mouse, 'label': 'Chuột / Phím'},
    ];

  void _showIconPicker() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: _iconOptions.length,
        itemBuilder: (context, index){
          final option = _iconOptions[index];
          final iconData = option['icon'] as IconData;

          return ListTile(
            leading: Icon(iconData, color: Colors.blue),
            title: Text(option['label']),
            trailing: _selectedIconCode == iconData.codePoint
              ? const Icon(Icons.check, color: Colors.green)
              : null,
            onTap: () {
              setState(() {
                _selectedIconCode = iconData.codePoint;
              });
              Navigator.pop(context);
            },
          );
        }
      )
    );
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
              //2. Row de chon icon
              Row(
                children: [
                  const Text("Chọn icon: "),
                  const SizedBox(width: 10),
                  //Hien thi icon dang chon
                  CircleAvatar(
                    child: Icon(
                      IconData(_selectedIconCode, fontFamily: 'MaterialIcons')
                    ),
                  ),
                  TextButton(
                    onPressed: () => _showIconPicker(),
                    child: const Text("Thay đổi"),
                  ),
                ],
              ),
              SizedBox(height: 15),
              //3. O nhap ten san pham
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Tên Linh Kiện'),
                validator: (val) => val!.isEmpty ? 'Không được để trống' : null,
              ),
              SizedBox(height: 15),
              //4. O nhap serial number
              TextFormField(
                controller: _snController,
                decoration: const InputDecoration(labelText: 'Số Serial (S/N)'),
                validator: (val) => val!.isEmpty ? 'Bắt buộc phải có Serial' : null,
              ),
              SizedBox(height: 15),
              //5. O nhap gia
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
