import 'package:flutter/material.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/screen/setting_screen.dart';
import 'inventory_screen.dart';
import 'brand_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const InventoryScreen(), // man hinh kho linh kien
    const BrandScreen(), // man hinh cac hang
    const SettingScreen(), // Man hinh setting
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //body se thay doi tuy theo _currentIndex
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        height: 90,
        color: Theme.of(context).colorScheme.surfaceContainer,
        child: SafeArea(
          top: false,
          child:SizedBox(
            height: 100,
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              items: const [
                BottomNavigationBarItem(
                icon: Icon(Icons.inventory_2_outlined),
                activeIcon: Icon(Icons.inventory_2),
                label: 'Kho hàng',
                ),
                BottomNavigationBarItem(
                icon: Icon(Icons.branding_watermark_outlined),
                activeIcon: Icon(Icons.branding_watermark),
                label: 'Thương hiệu',
                ),
                BottomNavigationBarItem(
                icon: Icon(Icons.settings_outlined),
                activeIcon: Icon(Icons.settings),
                label: 'Cài đặt',
                ),
              ],
            ),
          ) 
        ),
      ),
    );
  }
}