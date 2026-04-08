import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';

class LoginScreen extends StatefulWidget{
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>(); // Key quản lý trạng thái của khối Form (dùng để kích hoạt báo đỏ nếu người dùng nhập sai/thiếu)
  final _userController = TextEditingController(); // Bộ đọc/ghi dữ liệu từ ô nhập Tên đăng nhập
  final _passController = TextEditingController(); // Bộ đọc/ghi dữ liệu từ ô nhập Mật khẩu

  void _handleLogin() async {
    if(_formKey.currentState!.validate()) {
      final authProvider = context.read<AuthProvider>();

      //goi ham login tu Provider
      bool success = await authProvider.login(
        _userController.text.trim(),
        _passController.text.trim(),
      );

      if(success) {
        //Dang nhap thanh cong -> chuyen sang MainScreen
        if(mounted) {
          Navigator.pushReplacementNamed(context, '/main');
        }
      } else {
        //That bai -> hien lo tu provider
        if(mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(
              authProvider.errorMessage ?? "Lỗi đăng nhập",
              style: Theme.of(context).textTheme.bodyMedium,
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    //lay trang thai loading tu provider de hien thi vong xoay
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.deblur, size: 85,
                  color: Color.fromARGB(255, 17, 115, 243),
                ),
                const SizedBox(height: 20),
                const Text(
                  "QUẢN LÝ LINH KIỆN",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),

                //o nhap username
                TextFormField(
                  controller: _userController,
                  decoration: const InputDecoration(
                    labelText: "Tên đăng nhập",
                    prefixIcon: Icon(Icons.person, color: Color.fromARGB(187, 96, 165, 255)),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value!.isEmpty ? "Vui lòng nhập tên" : null,
                ),
                const SizedBox(height: 20),

                //o nhap pasword
                TextFormField(
                  controller: _passController,
                  obscureText: true, //An mat khau
                  decoration: const InputDecoration(
                    labelText: "Mật khẩu",
                    prefixIcon: Icon(Icons.lock, color: Color.fromARGB(187, 96, 165, 255)),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value!.length < 4 ? "Mật khẩu quá ngắn!" : null,
                ),
                const SizedBox(height: 30),

                //nut dang nhap
                SizedBox(
                  height: 53,
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
                      foregroundColor: Theme.of(context).colorScheme.onPrimary,
                    ),
                    child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("Đăng Nhập"),
                  ),
                ),

                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/register');
                  },
                  child: const Text(
                    "Chưa có tài khoản? Đăng ký ngay",
                    style: TextStyle(fontSize: 14, color: Color.fromARGB(255, 125, 123, 236)),
                  ),
                ),
              ],
            ),
          ),
        )
      ),
    );
  }
}
