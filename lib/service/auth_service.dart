import 'package:flutter/material.dart';

import '../model/user_model.dart';
import 'database_helper.dart';

class AuthService {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  //Chua nang dang nhap
  Future<UserModel?> signIn(String username, String password) async {
    final db = await _dbHelper.database;

    // Truy vấn tìm User khớp cả username và password
    // Lưu ý: Nếu có mã hóa (Hash), bạn phải băm password người dùng nhập 
    // rồi mới so sánh với chuỗi đã băm trong DB.
    final List<Map<String, dynamic>> maps = await db.query(
      'Users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );

    if (maps.isNotEmpty) {
      return UserModel.formMap(maps.first);
    }
    return null;
  }

  //2. Chuc nang Dang ky (Luu user moi)
  Future<bool> signUp(UserModel user) async {
    try {
      final db = await _dbHelper.database;

      //kiem tra xem username da ton tai chua de tranh loi Unique
      final List<Map<String, dynamic>> existingUser = await db.query(
        'Users',
        where: 'username = ?',
        whereArgs: [user.username],
      );

      if(existingUser.isNotEmpty) {
        return false; // username da ton tai
      }

      //thuc hien luu vao bang users
      await db.insert('Users',user.toMap());
      return true;
    } catch (e) {
      debugPrint("Lỗi Đăng Ký: $e");
      return false;
    }
  }

  // 3. Đổi mật khẩu
  Future<bool> updatePassword(String userId, String newPassword) async {
    try {
      final db = await _dbHelper.database;
      int count = await db.update(
        'Users',
        {'password': newPassword},
        where: 'id = ?',
        whereArgs: [userId],
      );
      return count > 0;
    } catch (e) {
      debugPrint("Lỗi Đổi mật khẩu: $e");
      return false;
    }
  }
}