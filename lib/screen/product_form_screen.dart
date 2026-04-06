import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/model/brand_model.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/provider/auth_provider.dart';
import '../model/product_model.dart';
import '../provider/brand_provider.dart';
import '../provider/inventory_provider.dart';

class AddProductScreen extends StatefulWidget {
  final Product? productToEdit;

  const AddProductScreen({super.key, this.productToEdit});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();

  //Cac controller de lay du lieu tu o nhap
  final _nameController = TextEditingController();
  final _quantityController = TextEditingController(text: '1'); // default = 1
  final _snController = TextEditingController();
  final _priceController = TextEditingController();

  int? _selectedBrandId; //Luu ID thuong hieu duoc chon

  @override
  void initState() {
    super.initState();

     //Neu co product truyen vao thi dien du lieu cu len form
    if(widget.productToEdit != null) {
      _selectedBrandId = widget.productToEdit!.brandId;
      _nameController.text = widget.productToEdit!.name;
      _quantityController.text = widget.productToEdit!.quantity.toString();
      _selectedIconCode = widget.productToEdit!.iconCode;
      _snController.text = widget.productToEdit!.serialNumber;
      _priceController.text = widget.productToEdit!.price.toString();
    }

    //Load danh sach thuong hieu de hien thi trong dropdown
    Future.microtask(() {
      // Kiểm tra nếu Widget vẫn còn hiển thị trên màn hình
      if (!mounted) return;

      context.read<BrandProvider>().loadBrands();
    });
  }

  void _saveForm() async {
    if(!_formKey.currentState!.validate()) return;

    //Gọi save() để kích hoạt onSaved của các trường
    _formKey.currentState?.save();
     
    if(_selectedBrandId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(
          "Vui lòng chọn hãng linh kiện!",
          style: Theme.of(context).textTheme.bodyMedium,
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;//Dung lai neu chua chon hang
    }

    //Object product (Dung chung cho ca add va update)
    final newProduct = Product(
      id: widget.productToEdit?.id, //giu id cu neu la update
      iconCode: _selectedIconCode,
      brandId: _selectedBrandId!,
      name: _nameController.text.trim(),
      quantity: int.tryParse(_quantityController.text) ?? 1,
      serialNumber: _snController.text.trim(),
      price: double.tryParse(_priceController.text) ?? 0.0,
    );

    bool success = false;

    //Thuc lien luu (Phan biet add va update) 
    if(widget.productToEdit == null) {
      //truyen brandName vao
      final selectedBrand = context.read<BrandProvider>().brands
        .firstWhere((b) => b.id == _selectedBrandId);
      success = await context.read<InventoryProvider>().addProduct(newProduct, selectedBrand.name);
    } else {
      success = await context.read<InventoryProvider>().updateProduct(newProduct);
    }

    //Phan hoi ve man hinh nguoi dung (Check succes va mounted)
    if(!mounted) return;

    if(success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:Text(widget.productToEdit == null ? 'Thêm sản phẩm thành công!' : 'Cập nhật sản phẩm thành công!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Lỗi: Không thể lưu dữ liệu"), backgroundColor: Colors.red,)
      );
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

    final authProvider = context.watch<AuthProvider>();

    final bool isAdmin = authProvider.isAdmin;

    if (widget.productToEdit != null && _selectedBrandId == null) {
    _selectedBrandId = widget.productToEdit!.brandId;
    }

    final currentBrand = brandProvider.brands.firstWhere(
      (b) => b.id == _selectedBrandId,
      orElse: () => Brand(id: 0, name: "N/A"),
    );
 
    return Scaffold(
      appBar: AppBar(
        // Nếu productToEdit khác null thì hiện "Cập nhật", ngược lại hiện "Thêm"
        title: Text(widget.productToEdit == null 
          ? 'Thêm linh kiện mới' 
          : 'Cập nhật linh kiện'),
          titleTextStyle: Theme.of(context).textTheme.displayLarge,
      centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              //1.Dropdown de chon thuong hieu
              DropdownButtonFormField<int>(
                initialValue: _selectedBrandId,
                decoration: InputDecoration(
                  labelText: 'Chọn Hãng',
                  // 1. Viền khi Admin dùng (Sáng màu)
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Color.fromARGB(255, 1, 32, 145), width: 2),
                  ),
                  // 2. VIỀN NGOÀI KHI USER DÙNG (Bị khóa)
                  // Đây là phần bạn cần để giống TextField disable ở ảnh b8d740
                  disabledBorder:  OutlineInputBorder(
                    borderSide: BorderSide(color: Color.fromARGB(255, 5, 17, 32), width: 2),
                  ),
                  filled: !isAdmin,
                  fillColor: isAdmin ? null : Colors.black26,
                ),

                // PHẦN QUAN TRỌNG: Ép kiểu chữ hiển thị
                selectedItemBuilder: (BuildContext context) {
                  return brandProvider.brands.map((brand) {
                    return Text(
                      brand.name,
                      style: TextStyle(
                        // Nếu là User (!isAdmin), ép màu xám mờ giống TextField
                        color: isAdmin ? Colors.white : Colors.grey.shade600, 
                        fontSize: 16,
                      ),
                    );
                  }).toList();
                },

                onChanged: isAdmin ? (newValue) {
                  // Khi người dùng chọn hãng khác, cập nhật lại biến logic
                  setState(() {
                    _selectedBrandId = newValue;
                  }); 
                } : null,

                onSaved: isAdmin ? (newValue) {
                  _selectedBrandId = newValue;
                } : null,

                items: brandProvider.brands.map((brand) {
                  return DropdownMenuItem<int>(
                    value: brand.id,
                    child: Text(
                      brand.name,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  );
                }).toList(),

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
                  if (isAdmin) 
                    TextButton(
                      onPressed: () => _showIconPicker(),
                      child: Text(
                        "Thay đổi",
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                ],
              ),
              SizedBox(height: 15),
              //3. O nhap ten san pham
              TextFormField(
                controller: _nameController,
                enabled: isAdmin,
                decoration: const InputDecoration(labelText: 'Tên Linh Kiện'),
                validator: (val) => val!.isEmpty ? 'Không được để trống' : null,
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: _quantityController,
                enabled: true,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Số lượng'),
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Vui lòng nhập số lượng';
                  if (int.tryParse(value) == 0) return 'Số lượng phải lớn hơn 0';
                  return null;
                },
              ),
              SizedBox(height: 15),
              //5. O nhap serial number
              TextFormField(
                controller: _snController,
                enabled: isAdmin,
                decoration: const InputDecoration(labelText: 'Số Serial (S/N)'),
                validator: (val) => val!.isEmpty ? 'Bắt buộc phải có Serial' : null,
              ),
              SizedBox(height: 15),
              //6. O nhap gia
              TextFormField(
                controller: _priceController,
                enabled: isAdmin,
                decoration: const InputDecoration(labelText: 'Giá nhập (VNĐ)'),
                keyboardType: TextInputType.number,
                validator: (val) {
                  // 1. Kiểm tra rỗng
                  if (val == null || val.isEmpty) {
                    return 'Vui lòng nhập giá sản phẩm';
                  }

                  // 2. Kiểm tra xem có phải là số hợp lệ không
                  final price = double.tryParse(val);
                  if (price == null) {
                    return 'Vui lòng nhập số hợp lệ (ví dụ: 150000)';
                  }

                  // 3. Kiểm tra giá nhỏ hơn 0 (Yêu cầu của bạn)
                  if (price < 0) {
                    return 'Giá sản phẩm không được nhỏ hơn 0';
                  }
                  
                  // 4. (Tùy chọn) Kiểm tra giá bằng 0 nếu bạn muốn bắt buộc phải có giá
                  if (price == 0) {
                    return 'Giá sản phẩm phải lớn hơn 0';
                  }

                  return null; // Hợp lệ
                },
              ),
              const SizedBox(height: 30),
              //Nut luu san pham moi
              ElevatedButton(
                onPressed: _saveForm,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Color.fromARGB(206, 19, 18, 34)
                ),
                child: Text(
                  'Lưu vào kho',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 17, 115, 243),
                  ),
                ),
              )
            ],
          )
        ),
      ),
    );
  }
}
