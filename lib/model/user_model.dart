class UserModel {
  final String id;       // Định danh hệ thống (String UUID)
  final String username; // Tên đăng nhập
  final String email;    // Để liên lạc/quên mật khẩu
  final String? fullName; // <--- Để dấu "?" nghĩa là có cũng được, không có cũng không sao
  final String role; 
  final String password;   // Quyền hạn (admin/staff) 

  UserModel({
    required this.id,
    required this.username,
    required this.email,
    this.fullName, // Không cần 'required'
    required this.role, 
    required this.password,  // Quyền hạn (admin/staff)
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,              // Khóa chính trong DB
      'username': username,
      'email': email,
      'fullName': fullName,  // Sẽ lưu NULL nếu biến này null
      'role': role,
      'password': password, // CHỈ thêm vào nếu bạn đang làm chức năng Đăng ký
    };
  }

  //Chuyen tu Map (Database) sang Object flutter
  factory UserModel.formMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      username: map['username'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'],
      role: map['role'] ?? 'user',
      password: map['password'] ?? '',
    );
  }
}

