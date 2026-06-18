<div align="center">
  <img src="assets/icon/5900198.png" alt="Logo" width="120" height="120">
  
  # 📖 NetTruyen - Ứng dụng Đọc Truyện (Flutter)
  
  **Dự án Mobile App (Đồ án sinh viên năm 3) - Ứng dụng đọc truyện tranh/truyện chữ trực tuyến đa nền tảng.**
  
  [![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
  [![Firebase](https://img.shields.io/badge/firebase-ffca28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com/)
  [![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
</div>

<br>

> *"Đây là dự án đầu tay được mình viết vào năm 3 đại học. Nó đánh dấu những bước đi đầu tiên của mình với Flutter, từ việc mày mò UI/UX đến tích hợp Backend với Firebase. Một dự án mang nhiều kỷ niệm và là nền tảng để mình tiếp tục phát triển trên con đường Mobile Developer."* 🚀

## 🌟 Giới thiệu

**NetTruyen App** là ứng dụng đọc truyện trực tuyến được xây dựng bằng framework **Flutter**, mang đến trải nghiệm mượt mà trên thiết bị di động. Ứng dụng mô phỏng lại các tính năng cốt lõi của một nền tảng truyện tranh chuyên nghiệp, kết hợp hệ thống người dùng đa dạng, diễn đàn thảo luận và các tính năng tương tác nạp tiền/VIP.

## ✨ Tính năng nổi bật

### 👤 Người dùng & Xác thực (Authentication)
*   Đăng ký / Đăng nhập / Đăng xuất an toàn bằng **Firebase Authentication**.
*   Quản lý thông tin cá nhân (Profile).

### 📚 Khám phá & Đọc Truyện
*   **Trang chủ (Home):** Hiển thị danh sách truyện mới cập nhật, truyện hot, đề cử.
*   **Tìm kiếm (Search):** Tìm kiếm truyện nhanh chóng theo tên, tác giả hoặc thể loại.
*   **Tủ sách cá nhân (My Book):** Lưu trữ truyện yêu thích, theo dõi lịch sử đọc.
*   Giao diện đọc truyện tùy chỉnh, mượt mà và tối ưu.

### 💬 Tương tác & Cộng đồng
*   **Diễn đàn (Forum):** Nơi người dùng đăng bài thảo luận, chia sẻ cảm nghĩ về các bộ truyện.
*   Bình luận, đánh giá truyện (Rating với `flutter_rating_bar`).

### 💎 Nâng cao: Hệ thống Kinh tế (Monetization)
*   **Ví điện tử (Wallet):** Quản lý số dư, lịch sử giao dịch.
*   **Nạp tiền (Charge Money):** Mô phỏng tính năng nạp tiền, quét mã QR thanh toán (`qr_flutter`).
*   **Gói VIP (VIP):** Nâng cấp tài khoản lên VIP để đọc truyện độc quyền hoặc loại bỏ quảng cáo.

### 🎨 Trải nghiệm Người dùng (UX/UI)
*   Hội tụ đầy đủ các quyền truy cập hệ thống: Đọc/Ghi bộ nhớ (truy cập hình ảnh) và hỗ trợ quảng cáo (`google_mobile_ads` với ID test mode).
*   Hỗ trợ Chế độ tối **(Dark Mode / Light Mode)** linh hoạt thông qua `Provider`.
*   Hiệu ứng lật thẻ mượt mà (`flip_card`), hiển thị thời gian linh hoạt (`timeago`).

### ⚙️ Quản trị viên (Admin)
*   Phân hệ **Admin Dashboard** để quản lý nội dung truyện, người dùng và các bài đăng trên diễn đàn _>>.

## 🛠 Công nghệ & Thư viện sử dụng

*   **Ngôn ngữ:** Dart
*   **Framework:** Flutter (Material Design 3 & Cupertino)
*   **State Management:** Provider (`provider`)
*   **Backend as a Service (BaaS):**
    *   **Firebase Core & Auth:** Xác thực người dùng.
    *   **Cloud Firestore & Realtime Database:** Lưu trữ dữ liệu truyện, comment, user.
    *   **Firebase Storage:** Lưu trữ hình ảnh (avatar người dùng, cover truyện, trang truyện).
    *   **Firebase Messaging:** Push Notifications.
*   **Các package nổi bật khác:**
    *   `google_mobile_ads` (Quảng cáo)
    *   `qr_flutter` (Mã QR)
    *   `table_calendar` (Lịch)
    *   `image_picker` (Chọn ảnh)
    *   `http` (Gọi API)

## 🚀 Cài đặt & Chạy dự án (Getting Started)

1. **Clone repository:**
   ```bash
   git clone https://github.com/trannguyenquocsang-2405/NetTruyen.git
   cd study_app
   ```

2. **Cài đặt các dependencies:**
   ```bash
   flutter pub get
   ```

3. **Thiết lập Firebase:**
   * Ứng dụng đã được tích hợp sẵn `firebase_options.dart`, tuy nhiên nếu bạn muốn chạy local, hãy kết nối với project Firebase của riêng bạn bằng Firebase CLI (`flutterfire configure`).

4. **Chạy ứng dụng:**
   ```bash
   flutter run
   ```

## 📸 Hình ảnh Demo

*(Tính năng thêm hình ảnh/gif demo của ứng dụng vào đây để nhà tuyển dụng dễ dàng hình dung)*
<div align="center">
  <img src="https://via.placeholder.com/200x400.png?text=Home+Screen" width="200" style="margin: 10px;">
  <img src="https://via.placeholder.com/200x400.png?text=Reading+Screen" width="200" style="margin: 10px;">
  <img src="https://via.placeholder.com/200x400.png?text=Profile+Screen" width="200" style="margin: 10px;">
</div>

---

**Cảm ơn bạn đã ghé thăm!** Nếu thấy project thú vị, đừng ngại để lại 1 ⭐️ cho repo nhé.
