import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../model/user_model.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>(); // Key quản lý trạng thái của Form (dùng để gọi hàm validate kiểm tra lỗi)
  final _userController = TextEditingController(); // Biến controller để đọc/ghi dữ liệu chữ từ ô Tên đăng nhập
  final _emaiController = TextEditingController(); // Biến controller để đọc/ghi dữ liệu chữ từ ô Email
  final _fullNameController = TextEditingController(); // Biến controller để đọc/ghi dữ liệu chữ từ ô Họ và Tên
  final _passController = TextEditingController(); // Biến controller để đọc/ghi dữ liệu chữ từ ô Mật khẩu
  final _confirmPassController = TextEditingController(); // Biến controller để đọc/ghi dữ liệu chữ từ ô Nhập lại Mật khẩu

  void _handleRegister() async {
    if (_formKey.currentState!.validate()) {
      //kiem tra khop mat khau
      if (_passController.text != _confirmPassController.text) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Mật khẩu nhập lại không khớp!")),
        );
        return;
      }

      final authProvider = context.read<AuthProvider>();

      //Tao doi tuong moi
      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        username: _userController.text.trim(),
        fullName: _fullNameController.text.trim(),
        email: _emaiController.text.trim(),
        password: _passController.text.trim(),
        role: 'user',
      );

      bool success = await authProvider.register(newUser);

      if (success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Đăng ký thành công! Hãy đăng nhập.",
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                "Đăng ký thất bại hoặc Username đã tồn tại!",
                style: TextStyle(color: Colors.white),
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
    final isLoading = context.watch<AuthProvider>().isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Đăng ký tài khoản"),
        titleTextStyle: Theme.of(context).textTheme.displayLarge,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Icon(
                Icons.app_registration_rounded,
                size: 85,
                color: Color.fromARGB(187, 96, 165, 255),
              ),
              const SizedBox(height: 20),

              //username
              TextFormField(
                controller: _userController,
                decoration: const InputDecoration(
                  labelText: "Tên đăng nhập",
                  prefixIcon: Icon(
                    Icons.person,
                    color: Color.fromARGB(187, 96, 165, 255),
                  ),
                ),
                validator: (val) => val!.isEmpty ? "Không được để trống" : null,
              ),
              const SizedBox(height: 15),

              //fullName
              TextFormField(
                controller: _fullNameController,
                decoration: const InputDecoration(
                  labelText: "Họ và tên",
                  prefixIcon: Icon(
                    Icons.badge_rounded,
                    color: Color.fromARGB(187, 96, 165, 255),
                  ),
                ),
              ),
              const SizedBox(height: 15),

              //email
              TextFormField(
                controller: _emaiController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(
                    Icons.email_rounded,
                    color: Color.fromARGB(187, 96, 165, 255),
                  ),
                ),
                validator: (val) =>
                    !val!.contains('@') ? "Email không hợp lệ" : null,
              ),
              const SizedBox(height: 15),

              //password
              TextFormField(
                controller: _passController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Mật khẩu",
                  prefixIcon: Icon(
                    Icons.lock,
                    color: Color.fromARGB(187, 96, 165, 255),
                  ),
                ),
                validator: (val) =>
                    val!.length < 4 ? "mật khẩu quá ngắn" : null,
              ),
              const SizedBox(height: 15),

              //confirm password
              TextFormField(
                controller: _confirmPassController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "Nhập lại Mật khẩu",
                  prefixIcon: Icon(
                    Icons.lock_reset,
                    color: Color.fromARGB(187, 96, 165, 255),
                  ),
                ),
                validator: (val) =>
                    val!.isEmpty ? "Vui lòng xác nhận lại" : null,
              ),
              const SizedBox(height: 30),

              //nut dăng ky
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : _handleRegister,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(
                      context,
                    ).appBarTheme.backgroundColor,
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "ĐĂNG KÝ NGAY",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color.fromARGB(255, 17, 115, 243),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
