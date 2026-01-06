# Hướng Dẫn Fix Lỗi Kết Nối Mạng

## 🔴 Vấn Đề
Khi đăng nhập, app báo lỗi kết nối mạng vì **backend server chưa chạy** hoặc **URL không đúng**.

## ✅ Giải Pháp

### Bước 1: Kiểm Tra Backend Server
Backend server **PHẢI đang chạy** trước khi test app.

```bash
# Kiểm tra xem backend có đang chạy không
# Thử truy cập: http://localhost:8000/docs
```

### Bước 2: Cấu Hình URL

Mở file: `lib/core/config/api_config.dart`

**Chọn 1 trong 3 options:**

#### Option 1: Backend chạy trên cùng máy (KHUYẾN NGHỊ cho test)
```dart
static const String baseUrl = 'http://localhost:8000';
```

#### Option 2: Backend chạy trên máy khác trong LAN
```dart
static const String baseUrl = 'http://192.168.1.XXX:8000'; // Thay XXX
```
- Tìm IP của máy chạy backend: `ipconfig` (Windows) hoặc `ifconfig` (Mac/Linux)
- Ví dụ: `http://192.168.1.105:8000`

#### Option 3: Backend deploy lên server
```dart
static const String baseUrl = 'https://your-domain.com';
```

### Bước 3: Hot Reload
Sau khi đổi URL, nhấn `r` trong terminal để hot reload.

## 🧪 Test Kết Nối

### Cách 1: Dùng Browser
Mở browser và truy cập:
```
http://localhost:8000/docs
```
Nếu thấy Swagger UI → Backend đang chạy ✅

### Cách 2: Dùng curl
```bash
curl http://localhost:8000/
```
Nếu có response → Backend đang chạy ✅

## 🐛 Debug

### Nếu vẫn lỗi, kiểm tra:

1. **Backend có chạy không?**
   ```bash
   # Kiểm tra port 8000
   lsof -i :8000  # Mac/Linux
   netstat -ano | findstr :8000  # Windows
   ```

2. **CORS có được config không?** (Quan trọng cho web)
   Backend phải allow CORS cho `http://localhost:XXXX`
   
   Python FastAPI example:
   ```python
   from fastapi.middleware.cors import CORSMiddleware
   
   app.add_middleware(
       CORSMiddleware,
       allow_origins=["*"],  # Hoặc ["http://localhost:XXXX"]
       allow_credentials=True,
       allow_methods=["*"],
       allow_headers=["*"],
   )
   ```

3. **Firewall có block không?**
   - Tắt firewall tạm thời để test
   - Hoặc allow port 8000

## 📱 Lưu Ý Theo Platform

### Web (Chrome) - BẠN ĐANG DÙNG
- ✅ Dùng `http://localhost:8000`
- ❌ KHÔNG dùng `http://192.168.1.XXX` (CORS issues)
- ⚠️ Backend PHẢI enable CORS

### Android Emulator
- ✅ Dùng `http://10.0.2.2:8000` (special IP cho emulator)
- ❌ KHÔNG dùng `localhost`

### Android Device (Real)
- ✅ Dùng `http://192.168.1.XXX:8000` (IP thật của máy backend)
- ⚠️ Phải cùng WiFi network

### iOS Simulator
- ✅ Dùng `http://localhost:8000`

## 🚀 Quick Fix

**Nếu bạn đang test trên Chrome và backend chạy local:**

1. Mở `lib/core/config/api_config.dart`
2. Đổi thành:
   ```dart
   static const String baseUrl = 'http://localhost:8000';
   ```
3. Nhấn `r` trong terminal Flutter
4. Thử đăng nhập lại

## ✅ Checklist

- [ ] Backend server đang chạy
- [ ] URL trong `api_config.dart` đúng
- [ ] CORS được enable (nếu test trên web)
- [ ] Hot reload app (`r` trong terminal)
- [ ] Test lại đăng nhập

Nếu vẫn lỗi, cho tôi biết:
1. Backend có đang chạy không?
2. URL bạn đang dùng là gì?
3. Error message cụ thể là gì?
