# 🏃‍♂️ Fitness App - PRM393

Ứng dụng quản lý sức khỏe toàn diện, hỗ trợ theo dõi chỉ số cơ thể, lịch sử tập luyện và quản trị hệ thống dành cho người dùng cá nhân và quản trị viên.

## YouTube demo: https://youtu.be/8CgNUD1vCvE
## GitHub: https://github.com/Tanh3005/Fitness.git
## Apkpure: https://apkpure.com/p/com.tunganh.fitnessprm

## 🌟 Tính năng chính

### 🛡️ Phân hệ Admin
* **Thống kê tổng quan:** Biểu đồ trực quan về tỉ lệ người dùng Premium và tăng trưởng hệ thống.
* **Quản lý người dùng:** Danh sách người dùng, duyệt trạng thái tài khoản.
* **Quản lý nội dung:** Cập nhật bài tập và thực đơn dinh dưỡng.

### 👤 Phân hệ Người dùng
* **Tính toán BMI:** Tự động tính toán và đưa ra lời khuyên dựa trên thể trạng.
* **Đồng hồ bấm giờ:** Chế độ đếm ngược tập luyện chuyên nghiệp, lưu lại lịch sử 10 lần gần nhất.
* **Cloud Sync:** Đồng bộ dữ liệu thời gian thực với Firebase.
* **Luyện tập:** Các bài tập luyện tại nhà chủ động lúc nào cũng có thể bắt đầu.
* **Dinh dưỡng:** Các bữa ăn dinh dưỡng phù hợp cho các mức độ chỉ số BMI.

---

## 🚀 Hướng dẫn chạy ứng dụng

### 1. Yêu cầu hệ thống
* Flutter SDK: `^3.0.0`
* Java JDK: `17` (hoặc bản tương đương trong Android Studio)
* Một thiết bị Android (thật hoặc ảo) chạy Android 7.0 trở lên.

### 2. Cài đặt môi trường
```powershell
# Tải thư viện
flutter pub get

# Chạy ứng dụng trên thiết bị đã kết nối
flutter run -d Chrome