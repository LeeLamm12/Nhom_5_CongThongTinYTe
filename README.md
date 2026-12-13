# Cổng thông tin y tế & hỗ trợ chẩn đoán hình ảnh AI

Bài tập lớn môn Lập trình Web ASPX. Nhóm: Lam, Bảo, Hân.

Công nghệ: ASP.NET Web Forms (.NET Framework), Entity Framework 6, SQL Server, Bootstrap 5.

## Chạy trên máy mới
1. Clone repo.
2. Chạy `Database/script.sql` trong SSMS để tạo lại CSDL `ClinicDB` và dữ liệu mẫu.
3. Chép `WebsiteYTe/WebsiteYTe/ConnectionStrings.config.example` thành `WebsiteYTe/WebsiteYTe/ConnectionStrings.config` (cùng thư mục với `Web.config`), sửa `data source` theo tên SQL Server trên máy bạn (không đưa file thật có thông tin máy/mật khẩu lên Git).
4. Mở solution `WebsiteYTe/WebsiteYTe.slnx` bằng Visual Studio, Build và chạy bằng IIS Express (`Login.aspx`).
5. Khi kiểm thử thủ công theo đặc tả, xem checklist tại [docs/Checklist_T1_T25.md](docs/Checklist_T1_T25.md).

## Quy tắc
Mỗi người một nhánh (`lam`, `bao`, `han`), gửi Pull Request vào `main`.
