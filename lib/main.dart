import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/provider/auth_provider.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/screen/register_screen.dart';
import 'package:quan_ly_linh_kien_dien_tu_flutter/screen/setting_screen.dart';
import '../provider/brand_provider.dart';
import '../screen/main_screen.dart';
import '../screen/login_screen.dart';
import '../provider/inventory_provider.dart';
import 'package:flutter/services.dart'; // Nhớ import cái này

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Thêm dòng này để cho phép chỉnh màu thanh hệ thống
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    systemNavigationBarColor: Colors.black, // Màu bạn muốn tràn xuống
    systemNavigationBarIconBrightness: Brightness.light, // Màu icon hệ thống (vạch trắng)
  ));

  runApp(
    //bao boc app bang toan bo provider
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => BrandProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],

      child:  MaterialApp(

        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/main': (context) => const MainScreen(),
          '/register': (context) => const RegisterScreen(),
          '/settings': (context) => const SettingScreen(),
        },

        theme: ThemeData(
          useMaterial3: true,

          //Tat di hieu ung mac dinh cua bottom navigation bar
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          splashColor: Colors.transparent,

          // 1. Định nghĩa bảng màu cơ bản (Không dùng Seed)
          colorScheme: const ColorScheme.light(
            primary: Color.fromARGB(206, 19, 18, 34),        // Màu chủ đạo (Nút bấm, Icon chính)
            onPrimary: Color.fromARGB(255, 17, 115, 243),    // Màu chữ trên nền primary
            surface: Color.fromARGB(255, 43, 42, 42),       // Màu nền của Card, Dialog
            error: Colors.red,           // Màu thông báo lỗi
            surfaceContainer: Color.fromARGB(255, 19, 21, 29),
          ),

          // 2. Định nghĩa các Theme lẻ cho từng Widget
          scaffoldBackgroundColor: const Color.fromARGB(255, 15, 37, 63), // Màu nền toàn app

          appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(255, 19, 21, 29),
            foregroundColor: Colors.white, // Màu chữ và icon trên AppBar
            elevation: 0,
          ),

          cardTheme: const CardThemeData(
            color: Color.fromARGB(255, 29, 42, 94),
            surfaceTintColor: Colors.transparent, // Xóa ánh tím Material 3
            elevation: 3,
            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            ),
          ),

          bottomNavigationBarTheme: const BottomNavigationBarThemeData(
            backgroundColor: Color.fromARGB(255, 19, 21, 29),
            selectedItemColor: Color.fromARGB(255, 17, 115, 243),
            unselectedItemColor: Color.fromARGB(255, 255, 255, 255),
            enableFeedback: false,
            type: BottomNavigationBarType.fixed,
          ),

          textTheme: const TextTheme(
            displayLarge: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 255, 255, 255), // Màu chữ bạn muốn
            ),
            // Chữ cho tiêu đề lớn (ví dụ tên linh kiện trong Card)
            bodyLarge: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 255, 255, 255), // Màu chữ bạn muốn
            ),
            // Chữ cho nội dung bình thường (ví dụ số lượng, mô tả)
            bodyMedium: TextStyle(
              fontSize: 14,
              color: Color.fromARGB(255, 255, 255, 255)
            ),
            bodySmall: TextStyle(
              fontSize: 12,
              color: Color.fromARGB(255, 204, 204, 204)
            ),
            labelLarge: TextStyle(
              fontSize: 16,
              color: Color.fromARGB(207, 22, 206, 38)
            ),
            labelMedium: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color.fromARGB(255, 20, 20, 20),
            ),
          ),

          inputDecorationTheme: InputDecorationTheme(
            // 1. Màu của label khi bình thường (chưa nhấn vào)
            labelStyle: const TextStyle(color: Color.fromARGB(255, 228, 228, 228), fontSize: 16),
             
            // 3. Màu của helperText hoặc hintText (nếu bạn cần)
            hintStyle: const TextStyle(color: Colors.grey),
            
            // Ngoài ra bạn có thể chỉnh luôn viền (Border) tại đây để đồng bộ màu
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color.fromARGB(255, 1, 32, 145), width: 2),
            ),
            focusedBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color.fromARGB(255, 17, 115, 243), width: 2),
            ),
            disabledBorder: const OutlineInputBorder(
              borderSide: BorderSide(color: Color.fromARGB(255, 5, 17, 32), width: 2),
            ),
          ),

          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            elevation: 2,           // Tắt bóng hoàn toàn
            highlightElevation: 0,
          ),

          listTileTheme: const ListTileThemeData(
            titleTextStyle: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          bottomSheetTheme: BottomSheetThemeData(
            backgroundColor: Color.fromARGB(206, 19, 18, 34),
            surfaceTintColor: Colors.transparent,
            modalBarrierColor: Colors.black.withValues(alpha: 0.7),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),

          // Cấu hình Theme cho toàn bộ Dialog trong App
          dialogTheme: DialogThemeData(
            backgroundColor: Color.fromARGB(255, 19, 21, 29), // Màu nền bạn muốn
            surfaceTintColor: Colors.transparent, // Xóa ánh tím Material 3 để hiện đúng màu trắng
            barrierColor: Colors.black.withValues(alpha: 0.7),
            
            // Bạn có thể chỉnh thêm độ bo góc và đổ bóng tại đây
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 2,
            
            // Chỉnh màu chữ tiêu đề và nội dung mặc định cho Dialog
            titleTextStyle: const TextStyle(
              color: Colors.blue, 
              fontSize: 20, 
              fontWeight: FontWeight.bold
            ),
            contentTextStyle: const TextStyle(
              color: Colors.black87, 
              fontSize: 16
            ),
          ),
         ),
        debugShowCheckedModeBanner: false,
      ),
    )
  );
}



