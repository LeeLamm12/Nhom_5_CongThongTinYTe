# Triển khai trên IIS (chủ đề 7)

## 1. Chuẩn bị
- Bật IIS: Control Panel > Programs > Turn Windows features on or off > Internet Information Services,
  tick thêm **ASP.NET 4.8** (Application Development Features).
- Cài SQL Server, chạy `Database/script.sql` để tạo `ClinicDB`.

## 2. Publish
- Visual Studio: chuột phải project `WebsiteYTe` > Publish > Folder > `C:\inetpub\ClinicWeb`.
- Trong `C:\inetpub\ClinicWeb`, tạo `ConnectionStrings.config` (chép từ `.example`), sửa chuỗi kết nối.

## 3. Tạo Application Pool và Site
- IIS Manager > Application Pools > Add: tên `ClinicPool`, **.NET CLR v4.0**, **Integrated**.
- Sites > Add Website: tên `ClinicWeb`, Physical path `C:\inetpub\ClinicWeb`, Application pool `ClinicPool`,
  Binding HTTP cổng 80 (hoặc cổng khác nếu 80 bận; khi đó ngrok phải trỏ cùng cổng).

## 4. Quyền thư mục Uploads
- Chuột phải `C:\inetpub\ClinicWeb\Uploads` > Properties > Security: cấp **Modify** cho `IIS_IUSRS`
  (và cho `IIS AppPool\ClinicPool` nếu cần).

## 5. Kết nối SQL Server
- Nên dùng SQL Authentication với tài khoản quyền hạn chế (ví dụ tạo login/user riêng chỉ có quyền
  trên `ClinicDB`), đổi chuỗi kết nối tương ứng. Không để mật khẩu thật trong Git.
- Bật TCP/IP trong SQL Server Configuration Manager nếu máy khác cần kết nối.

## 6. Kiểm tra
- Mở `http://localhost/Login.aspx`, đăng nhập `admin@gmail.com` / `123456`.
- Thử tải ảnh X-quang ở trang bệnh án (kịch bản T25).
- Chụp ảnh IIS Manager (Sites, Application Pools, Bindings) bổ sung vào mục triển khai của báo cáo.
