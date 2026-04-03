import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/brand_provider.dart';
import '../screen/main_screen.dart';
import '../provider/inventory_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    //bao boc app bang toan bo provider
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => BrandProvider()),
      ],
      child: const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: MainScreen(),
      ),
    )
  );
}



