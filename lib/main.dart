import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/component_provider.dart';
import '../screen/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    //bao boc app bang toan bo provider
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ComponentProvider()),
      ],
      child: const MyApp(),
    )
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Quản lý Linh Kiện Máy Tính',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: HomeScreen(),
    );
  }
}


