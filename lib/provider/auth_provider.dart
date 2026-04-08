import 'package:flutter/material.dart';
import '../model/user_model.dart';
import '../service/auth_service.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  //Getter de cac man hinh UI truy cap du lien
  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  //bien check nhanh co phai admin khong
  bool get isAdmin => _currentUser?.role == 'admin';
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  //Ham xu ly dang nhap
  Future<bool> login(String username, String password) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      //Goi service de kiem tra DB
      final user = await _authService.signIn(username, password);

      if (user != null) {
        _currentUser = user;
        _setLoading(false);
        notifyListeners();
        return true;
      } else {
        _errorMessage = "Sai tên đăng nhập hoặc mật khẩu!";
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _errorMessage = "Lỗi kết nối hệ thống!";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> changePassword(String oldPassword, String newPassword) async {
    if (_currentUser == null) return false;
    _setLoading(true);
    _errorMessage = null;

    try {
      // 1. Kiểm tra mật khẩu cũ bằng cách mô phỏng đăng nhập lại
      final user = await _authService.signIn(_currentUser!.username, oldPassword);
      if (user == null) {
        _errorMessage = "Mật khẩu cũ không chính xác!";
        _setLoading(false);
        return false;
      }
      
      // 2. Cập nhật mật khẩu mới
      bool success = await _authService.updatePassword(_currentUser!.id, newPassword);
      if (!success) {
        _errorMessage = "Lỗi khi cập nhật mật khẩu mới!";
      } else {
        // Cập nhật state nội bộ
        _currentUser = UserModel(
          id: _currentUser!.id,
          username: _currentUser!.username,
          password: newPassword,
          email: _currentUser!.email,
          fullName: _currentUser!.fullName,
          role: _currentUser!.role,
        );
      }
      
      _setLoading(false);
      return success;
    } catch (e) {
      _errorMessage = "Lỗi kết nối hệ thống!";
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register(UserModel user) async {
    _isLoading = true;
    notifyListeners();
    bool success = await _authService.signUp(user);
    _isLoading = false;
    notifyListeners();
    return success;
  }

  //Ham xu ly dang xuat
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  //Ham noi bo de cap nhat trang thai loading
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
