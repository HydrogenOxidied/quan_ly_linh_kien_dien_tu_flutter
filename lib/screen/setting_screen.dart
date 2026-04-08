import 'package:app_settings/app_settings.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/provider/auth_provider.dart';
import 'change_password_screen.dart';

class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //Lay thong tin user hien tai tu AuthProvider
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Cài đặt hệ thống"), centerTitle: true),
      body: ListView(
        children: [
          //phan 1 header hien thi thong tin user
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blue.withValues(alpha: 0.1),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 35,
                  child: Icon(Icons.person, size: 40),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user?.fullName ?? "Người dùng",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      "Role: ${user?.role ?? 'N?A'}",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      user?.email ?? "",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          //Phan 2 cac tuy chon cai dat
          ListTile(
            leading: const Icon(
              Icons.notifications_outlined,
              color: Color.fromARGB(202, 17, 115, 243),
            ),
            title: const Text("Thông báo"),
            trailing: const Icon(
              Icons.chevron_right,
              color: Color.fromARGB(201, 118, 170, 238),
            ),
            onTap: () {
              AppSettings.openAppSettings(type: AppSettingsType.notification);
            },
          ),
          ListTile(
            leading: const Icon(
              Icons.security,
              color: Color.fromARGB(202, 17, 115, 243),
            ),
            title: const Text("Đổi mật khẩu"),
            trailing: const Icon(
              Icons.chevron_right,
              color: Color.fromARGB(201, 118, 170, 238),
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ChangePasswordScreen(),
                ),
              );
            },
          ),
          const ListTile(
            leading: Icon(
              Icons.info_outline,
              color: Color.fromARGB(202, 17, 115, 243),
            ),
            title: Text("Thông tin ứng dụng"),
            trailing: Icon(
              Icons.chevron_right,
              color: Color.fromARGB(201, 118, 170, 238),
            ),
          ),

          const Divider(), //Dau gach ngang phan cach
          //phan 3: nut dang xuat
          Padding(
            padding: const EdgeInsetsGeometry.symmetric(
              horizontal: 20,
              vertical: 10,
            ),
            child: ElevatedButton(
              onPressed: () => _showLogoutDialog(context),
              style: ElevatedButton.styleFrom(
                //thiet ke nut dang xuat mau do
                backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
                side: const BorderSide(color: Colors.red),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 2,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout, color: Colors.red),
                  SizedBox(width: 10),
                  Text(
                    "ĐĂNG XUẤT",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  //ham hien thi hop thoai xac nhann dang xuat
  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Xác nhận"),
        content: Text(
          "Bạn có chắc chắc muốn đăng xuất không?",
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Hủy"),
          ),
          TextButton(
            onPressed: () {
              //Goi ham logout trong provider
              context.read<AuthProvider>().logout();
              //Quay lai man hinh Login va xoa het lich su chuyen trang cu
              Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
            },
            child: const Text("Đăng xuất", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
