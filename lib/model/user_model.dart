class UserModel {
  final String id;       // Định danh hệ thống (String UUID)
  final String username; // Tên đăng nhập
  final String password;   // Quyền hạn (admin/staff) 
  final String email;    // Để liên lạc/quên mật khẩu
  final String? fullName; // <--- Để dấu "?" nghĩa là có cũng được, không có cũng không sao
  final String role; 


  UserModel({
    required this.id,
    required this.username,
    required this.password,// Quyền hạn (admin/staff)
    required this.email,
    this.fullName, // Không cần 'required'
    required this.role, 
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,              // Khóa chính trong DB
      'username': username,
      'password': password,
      'email': email,
      'fullName': fullName,  // Sẽ lưu NULL nếu biến này null
      'role': role, // CHỈ thêm vào nếu bạn đang làm chức năng Đăng ký
    };
  }

  //Chuyen tu Map (Database) sang Object flutter
  factory UserModel.formMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id']?.toString() ?? '',
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      email: map['email'] ?? '',
      fullName: map['fullName'],
      role: map['role'] ?? 'user',
    );
  }
}

