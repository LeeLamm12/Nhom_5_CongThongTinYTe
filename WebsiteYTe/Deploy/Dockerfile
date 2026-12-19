# Dockerfile cho ASP.NET Web Forms (.NET Framework 4.8) - Cổng thông tin y tế
# LƯU Ý: Web Forms chạy trên .NET Framework nên BẮT BUỘC dùng Windows container.
# Docker Desktop trên Windows 11 Home chỉ chạy Linux container, vì vậy nhóm
# KHÔNG build/chạy thử được trên máy của các thành viên (xem Deploy/README_Docker.md).
# Cần máy Windows 10/11 Pro hoặc Enterprise (hoặc Windows Server) để build và chạy.

FROM mcr.microsoft.com/dotnet/framework/aspnet:4.8

# Thư mục "publish" tạo từ Visual Studio: chuột phải project WebsiteYTe > Publish > Folder
# (xuất ra Deploy/publish). Không đưa ConnectionStrings.config thật lên Git.
WORKDIR /inetpub/wwwroot
COPY publish/ .

# Thư mục lưu ảnh tải lên (X-quang, ảnh đại diện bác sĩ)
RUN powershell -Command "New-Item -ItemType Directory -Force -Path C:\inetpub\wwwroot\Uploads\xray, C:\inetpub\wwwroot\Uploads\avatars | Out-Null; icacls C:\inetpub\wwwroot\Uploads /grant 'IIS_IUSRS:(OI)(CI)M' /T"

EXPOSE 80
