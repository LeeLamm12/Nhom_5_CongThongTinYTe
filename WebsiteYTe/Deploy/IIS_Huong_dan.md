# Hướng dẫn triển khai ClinicWeb lên IIS

## 1. Yêu cầu

- Windows 10/11 có hỗ trợ IIS và các thành phần ASP.NET cần thiết
- SQL Server (bật chế độ Mixed Mode)
- .NET Framework 4.8
- Visual Studio để Publish

## 2. Bật IIS và ASP.NET 4.8

Control Panel → Turn Windows features on or off:

- Internet Information Services → Web Management Tools → **IIS Management Console**
- Internet Information Services → World Wide Web Services → Application Development Features → **ASP.NET 4.8**

Sau khi bật xong, khởi động lại máy nếu Windows yêu cầu.

## 3. Publish từ Visual Studio

1. Chuột phải project web → **Publish**.
2. Chọn **Folder**, đường dẫn: `C:\inetpub\ClinicWeb`.
3. Configuration: **Release** → **Publish**.

Thư mục sau khi publish gồm: `bin`, `Content`, `Uploads`, `UserControls`, `Web.config` và các trang `.aspx`.

## 4. Application Pool

IIS Manager → Application Pools → **Add Application Pool**:

| Thiết lập | Giá trị |
|---|---|
| Name | `ClinicPool` |
| .NET CLR version | v4.0 |
| Managed pipeline mode | Integrated |

![Application Pool](images/application_pool.jpg)

## 5. Tạo Site

IIS Manager → Sites → **Add Website**:

| Thiết lập | Giá trị |
|---|---|
| Site name | `ClinicWeb` |
| Application pool | `ClinicPool` |
| Physical path | `C:\inetpub\ClinicWeb` |
| Binding | http, port 80, IP `*` |

Vì `Default Web Site` cũng dùng port 80 nên phải **Stop** site này trước để `ClinicWeb` khởi động được.

![Danh sách Site](images/iis_sites.jpg)

Cấu hình Bindings của site `ClinicWeb`:

![Bindings](images/iis_bindings.jpg)

## 6. Phân quyền thư mục Uploads

Chuột phải thư mục `Uploads` → Properties → Security → Edit → Add **IIS_IUSRS** → cấp quyền **Modify** (gồm Read, Write).

Chỉ cấp quyền ghi cho riêng thư mục `Uploads`, không cấp cho toàn bộ site.

![Quyền IIS_IUSRS trên Uploads](images/uploads_permission.jpg)

## 7. Tài khoản SQL quyền hạn chế

Tạo tài khoản `clinic_app` chỉ có quyền đọc/ghi dữ liệu trong CSDL của ứng dụng:

```sql
CREATE LOGIN clinic_app WITH PASSWORD = N'<MatKhauManh>', CHECK_POLICY = ON;
GO
USE ClinicDB;
CREATE USER clinic_app FOR LOGIN clinic_app;
ALTER ROLE db_datareader ADD MEMBER clinic_app;
ALTER ROLE db_datawriter ADD MEMBER clinic_app;
```

Đổi chuỗi kết nối trong `Web.config` của bản triển khai sang SQL Authentication (`user id=clinic_app;password=...`).

Lưu ý: mật khẩu thật chỉ đặt trong `Web.config` trên máy chạy IIS, không đưa lên GitHub.

## 8. Kiểm thử

Mở `http://localhost/` và chạy kịch bản **T25**.

Kết quả: ![Kết quả T25 - 1](images/t25_1.jpg)

![Kết quả T25 - 2](images/t25_2.jpg)

## 9. Lỗi thường gặp

| Lỗi | Nguyên nhân / cách xử lý |
|---|---|
| HTTP 500.19 | Thiếu ASP.NET 4.8 hoặc Application Pool sai pipeline |
| Site không khởi động, báo trùng port | `Default Web Site` vẫn đang chạy ở port 80, cần Stop |
| `Login failed for user 'clinic_app'` | Chưa bật Mixed Mode, sai mật khẩu hoặc chưa tạo user trong CSDL |
| Upload file bị lỗi | Thiếu quyền ghi của `IIS_IUSRS` trên thư mục `Uploads` |
