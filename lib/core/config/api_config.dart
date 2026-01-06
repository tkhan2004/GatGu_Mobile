/// API Configuration
class ApiConfig {
  // Đổi URL này thành địa chỉ backend của bạn
  
  // Option 1: Nếu backend chạy trên máy local (cùng máy với Flutter)
  static const String baseUrl = 'http://localhost:8000';
  
  // Option 2: Nếu backend chạy trên máy khác trong mạng LAN
  // static const String baseUrl = 'http://192.168.1.XXX:8000'; // Thay XXX bằng IP thật
  
  // Option 3: Nếu backend deploy lên server
  // static const String baseUrl = 'https://your-domain.com';
  
  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
