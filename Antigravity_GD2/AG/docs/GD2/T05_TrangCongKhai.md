# T05 – Trang công khai + lỗi + footer

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 5.1 (P-07), 5.4, 8 (BR-18, 30, 35), 13. Các trang này **không** kiểm tra đăng nhập (khách xem được), trừ khi ghi khác.
Dùng Bootstrap 5 của Master; ảnh miễn phí hoặc placeholder, không dùng ảnh người thật.

## Trang
ĐÃ CÓ sẵn khung ở GĐ1 (chỉ nâng cấp, không tạo lại): `Default.aspx`, `Error.aspx`, `FrmAccessDenied.aspx`. Menu Master đã có link tới FrmServices/FrmNews; **chưa có** link Giới thiệu/Liên hệ.
Ảnh mẫu X-quang: `script.sql` tham chiếu `~/Uploads/mau_xquang_1..3.png` nhưng file chưa tồn tại → tạo 3 ảnh PNG placeholder hợp lệ (script Python/PowerShell sinh ảnh xám 600x600 có chữ "MẪU", không dùng ảnh bệnh nhân thật) đặt trong `Uploads/` và thêm vào csproj.
1. `Default.aspx`: trang chủ giới thiệu phòng khám (hero, 3 điểm nổi bật, nút tới Danh sách bác sĩ / Dịch vụ / Tin tức). HTML + Bootstrap, không cần code-behind nghiệp vụ.
2. `FrmGioiThieu.aspx`, `FrmLienHe.aspx`: HTML tĩnh (địa chỉ, giờ làm việc 08:00–11:30 & 13:30–16:30, số điện thoại giả). Không form gửi dữ liệu.
3. `FrmServices.aspx`: `Repeater` dịch vụ **IsActive**, hiện tên, mô tả, **giá** (VND); sắp xếp theo tên. Mã hóa đầu ra.
4. `FrmNews.aspx`: `ListView`+`DataPager` hoặc Repeater + phân trang 5/trang, ô tìm tiêu đề (`Contains`), mới nhất trước; mỗi tin link `FrmNewsDetail.aspx?id=`.
5. `FrmNewsDetail.aspx`: nhận `?id=`; `int.TryParse`; không có → thông báo "Không tìm thấy". **Nội dung tin là văn bản thuần, mã hóa khi hiển thị** (T20); xuống dòng bằng cách thay `\n` → `<br/>` SAU khi HtmlEncode.
6. `Error.aspx`: trang lỗi chung, **không** hiện chi tiết kỹ thuật, nút về trang chủ.
7. `FrmAccessDenied.aspx`: "Bạn không có quyền truy cập trang này" + nút về trang chủ (và về Login nếu chưa đăng nhập).
8. Footer/liên hệ trong `MPMain.Master`: **chỉ phần này được sửa Master**, chỉ thêm HTML footer + kiểm tra menu đã có link tới các trang công khai (Default, Dịch vụ, Tin tức, Giới thiệu, Liên hệ) cho khách; thiếu thì thêm. Không đụng logic code-behind của Master.

## Test: T17 (khách mở FrmNews, FrmServices, FrmGioiThieu), T20, T24 (đến FrmAccessDenied), cố ý gây lỗi → Error.aspx không lộ stack trace (cần `customErrors` trong Web.config đã bật ở GĐ1; nếu thiếu → báo "YÊU CẦU THAY ĐỔI").
