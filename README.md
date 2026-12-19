# Cổng thông tin y tế & hỗ trợ chẩn đoán hình ảnh AI

Bài tập lớn môn Lập trình Web ASPX.

Hệ thống cho bệnh nhân đặt lịch khám, bác sĩ lập bệnh án và duyệt kết quả gợi ý của AI (mô phỏng), quản trị viên quản lý danh mục và xem thống kê.

**Công nghệ:** ASP.NET Web Forms (.NET Framework 4.8), Entity Framework 6 (Code First from database), SQL Server 2016+, Bootstrap 5.

## Chạy trên máy mới
1. Clone repo.
2. Chạy `Database/script.sql` trong SSMS để tạo lại CSDL `ClinicDB` và dữ liệu mẫu. Script xóa rồi tạo lại CSDL nên có thể chạy lại để reset dữ liệu.
3. Chép `WebsiteYTe/WebsiteYTe/ConnectionStrings.config.example` thành `WebsiteYTe/WebsiteYTe/ConnectionStrings.config` (cùng thư mục với `Web.config`), sửa `data source` theo tên SQL Server trên máy bạn. Không đưa file thật có thông tin máy hoặc mật khẩu lên Git.
4. Mở solution `WebsiteYTe/WebsiteYTe.slnx` bằng Visual Studio, Build và chạy bằng IIS Express (bắt đầu từ `Login.aspx`).

## Tài khoản demo
Mật khẩu chung: `123456`

| Vai trò | Email |
| --- | --- |
| Quản trị viên | `admin@gmail.com` |
| Bác sĩ | `nguyenvanan@gmail.com` |
| Bệnh nhân | `vothilan@gmail.com` |

Đăng nhập sai 5 lần liên tiếp thì bị khóa 5 phút. Mở khóa nhanh trong SSMS:
`UPDATE Users SET IsLocked = 0, FailedLoginCount = 0, LockoutUntil = NULL;`

## Kiểm thử
25 kịch bản kiểm thử thủ công (T1–T25) và kết quả: [docs/Checklist_T1_T25.md](docs/Checklist_T1_T25.md). Ảnh minh chứng nằm trong `docs/KiemThu/`.

## Triển khai
Thư mục `Deploy/` chứa hướng dẫn và tệp hỗ trợ:
- [IIS_Huong_dan.md](Deploy/IIS_Huong_dan.md): triển khai trên IIS.
- [Ngrok_Hosting_Huong_dan.md](Deploy/Ngrok_Hosting_Huong_dan.md): ngrok và hosting miễn phí.
- [README_Docker.md](Deploy/README_Docker.md) và `Dockerfile`: đóng gói Docker (cần Windows container).
- `cap_quyen_clinic_app.sql`: cấp quyền cho tài khoản SQL `clinic_app`.

**Lưu ý:** `script.sql` xóa và tạo lại CSDL, nên khi chạy IIS với tài khoản `clinic_app`, sau mỗi lần chạy lại `script.sql` phải chạy tiếp `Deploy/cap_quyen_clinic_app.sql`. Nếu không, trang đăng nhập báo lỗi `Login failed for user 'clinic_app'`.

## Quy trình làm việc
Làm việc theo nhánh, hợp nhất vào `main` bằng Pull Request.
