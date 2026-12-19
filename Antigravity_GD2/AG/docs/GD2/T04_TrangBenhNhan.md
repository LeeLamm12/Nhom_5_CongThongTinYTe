# T04 – Trang bệnh nhân: FrmDoctorList, FrmMyAppointments, FrmMyRecords

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 5.1, 5.4, 6, 8 (BR-07, 10, 13, 17, 18, 26). Phụ thuộc: T00.

## FrmDoctorList (Patient hoặc khách? → theo BR-18 trang này CẦN đăng nhập, vai trò Patient)
- `ListView` + `DataPager` (6 thẻ/trang) hiển thị bác sĩ: ảnh (`AvatarPath`; rỗng → ảnh mặc định trong `Uploads/`/`Content`), tên, khoa, chuyên khoa, nút "Đặt lịch" → `FrmBookAppointment.aspx?doctorId=`.
- Chỉ bác sĩ **không bị khóa** (`x.Users.IsLocked == false` (nav property của `Doctors` tên là `Users`)).
- Lọc: `ddlDepartment` (nạp `!IsPostBack`, mục "Tất cả khoa"); tìm: `txtSearch` → `Where(x => x.Users.FullName.Contains(...))`; sắp xếp tên A–Z. Giữ lọc/trang bằng ViewState. Đổi trang đúng khi có lọc (`PagePropertiesChanging` → nạp lại).
- Đường dẫn ảnh phải mã hóa/an toàn.

## FrmMyAppointments
- GridView lịch của **bệnh nhân đang đăng nhập**, mới nhất trước, 10/trang, lọc `ddlStatus`, trạng thái bằng `UCStatusBadge`.
- Nút **Hủy** (Pending/Confirmed và **chưa có bệnh án**, BR-07, 26); ô lý do tùy chọn với bệnh nhân (BR-10); ghi `CancelReason`, `CancelledBy = "Patient"`. Server kiểm lại sở hữu (`PatientId`).
- Lịch Completed có link "Xem bệnh án" → `FrmMyRecords`.

## FrmMyRecords
- Bệnh án của bệnh nhân **chỉ khi lịch Completed** (BR-13), kèm bác sĩ, ngày khám, ghi chú, đơn thuốc.
- Các lượt chẩn đoán: **chỉ Approved** (BR-17): nhãn AI, độ tin cậy, kết luận bác sĩ, ảnh (nếu có). Không hiện PendingReview/Rejected (T13).
- `ListView` hoặc `Repeater` lồng; tất cả mã hóa đầu ra.

## Test: T4, T13; bệnh nhân A không thấy dữ liệu của B bằng cách đổi tham số.
