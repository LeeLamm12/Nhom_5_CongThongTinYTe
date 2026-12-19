# Docker (chủ đề 10) - mức tối thiểu

## Vì sao Web Forms cần Windows container
Ứng dụng chạy trên .NET Framework 4.8 (IIS + ASP.NET), nên ảnh nền phải là
`mcr.microsoft.com/dotnet/framework/aspnet:4.8` và container phải là **Windows container**.

## Hạn chế của nhóm
Cả ba máy dùng **Windows 11 Home**. Theo tài liệu Docker, Docker Desktop trên Windows Home
chỉ chạy Linux container, nên không chuyển sang Windows container được. Vì vậy nhóm chỉ
nộp `Dockerfile` và giải thích; chưa build/chạy thử được. Đây là hạn chế về môi trường.

## Cách build và chạy (trên máy Windows Pro/Enterprise)
1. Mở Docker Desktop, chuyển sang **Windows containers** (menu khay hệ thống).
2. Visual Studio: chuột phải project `WebsiteYTe` > Publish > Folder > xuất vào `Deploy/publish`.
3. Trong `Deploy/publish`, tạo `ConnectionStrings.config` trỏ đến SQL Server
   (dùng SQL Authentication và địa chỉ IP máy chủ, không dùng `localhost`).
4. Chạy trong thư mục `Deploy`:

       docker build -t clinicweb .
       docker run -d -p 8080:80 --name clinicweb clinicweb

5. Mở `http://localhost:8080/Login.aspx`.

## Hướng giải quyết nếu không có Windows Pro
- Dùng máy Windows bản Pro trở lên hoặc Windows Server.
- Hoặc chuyển ứng dụng sang .NET (Core) để chạy Linux container (ngoài phạm vi đề tài).
