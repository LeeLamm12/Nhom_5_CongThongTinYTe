# T07 – FrmAdminServices + FrmAdminNews + FrmAdminStats

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 5.3 (A-04, 05, 06), 5.4, 8 (BR-29, 30, 35), T16, T18, T20. Vai trò: **Admin**.

## FrmAdminServices (CRUD đủ 4 thao tác – demo chính của chủ đề 2)
GridView: tên, mô tả, giá, hiện/ẩn. **Tìm** tên (`Contains`), **lọc** hiện/ẩn, **sắp xếp** theo giá, 10/trang, ViewState.
Thêm / Sửa / **Ẩn-Hiện** / Xóa. Tên duy nhất (trim), **giá ≥ 0** (RangeValidator/CompareValidator + kiểm server). Dịch vụ **đã có lịch hẹn thì không xóa**, chỉ ẩn (BR-29, T18); có thông báo rõ.

## FrmAdminNews (BR-30)
GridView: tiêu đề, ngày đăng; **tìm** tiêu đề, **sắp xếp** ngày đăng giảm dần, 10/trang. Thêm / Sửa / Xóa. `PostedAt = DateTime.Now`, `AuthorUserId` = admin đang đăng nhập. **Nội dung là văn bản thuần**: `TextBox` multiline, giữ `ValidateRequest` mặc định (không tắt), lưu nguyên văn, **mã hóa khi hiển thị** (T20: `<script>alert(1)</script>` hiện thành chữ). Nếu `ValidateRequest` chặn khi nhập `<script>`, bắt `HttpRequestValidationException` ở mức trang hoặc hướng dẫn: T20 phải chứng minh "không chạy script"; **báo cáo rõ hành vi thực tế** và đề xuất cách trình bày trong báo cáo.

## FrmAdminStats (A-04, T16)
Đúng **4 chỉ số**, mỗi chỉ số một GridView, dùng LINQ `GroupBy`:
1. Lịch hẹn theo **trạng thái**. 2. Lịch hẹn theo **ngày**. 3. Bác sĩ theo **khoa**. 4. Lượt chẩn đoán theo **trạng thái**.
Chỉ hiện số liệu tổng hợp, **tuyệt đối không có tên/thông tin cá nhân** bệnh nhân. Hiện đủ nhóm (kể cả nhóm 0 cho trạng thái) là điểm cộng.

## Test: T16, T18, T20; CRUD đủ bốn thao tác trên FrmAdminServices.
