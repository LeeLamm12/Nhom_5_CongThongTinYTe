# ngrok và hosting miễn phí (chủ đề 9)

## ngrok
1. Tạo tài khoản và tải ngrok tại https://ngrok.com/ , cài đặt trên Windows.
2. Chạy lệnh gắn token (lấy trong trang quản lý ngrok):

       ngrok config add-authtoken <TOKEN_CUA_BAN>

3. Khi site đang chạy trên IIS (cổng 80), chạy:

       ngrok http 80

4. ngrok in ra địa chỉ `https://....ngrok-free.app`; gửi cho thành viên khác để thử từ điện thoại hoặc máy khác.
5. Hạn chế: máy chạy IIS phải bật; địa chỉ có thể đổi theo phiên với gói miễn phí.

## Hosting miễn phí (SmarterASP.NET)
1. Đăng ký gói dùng thử/miễn phí (kiểm tra điều kiện hiện tại trên trang nhà cung cấp).
2. Tạo website và cơ sở dữ liệu SQL Server trong bảng điều khiển.
3. Chạy `Database/script.sql` trên CSDL của hosting (qua công cụ quản trị DB của nhà cung cấp).
4. Publish mã nguồn (FTP hoặc Web Deploy), sửa chuỗi kết nối trong `ConnectionStrings.config`.
5. Hạn chế: giới hạn tài nguyên và điều kiện gói miễn phí do nhà cung cấp quy định.
