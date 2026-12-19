# T02 – FrmDoctorAppointments (lịch của bác sĩ)

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 5.2, 5.4, 7.1, 8 (BR-07, 08, 09, 10, 18, 26). Phụ thuộc: T00 (UCStatusBadge; chưa có thì dùng Label tạm rồi ghi chú).
Vai trò: **Doctor**. `DoctorId` lấy từ người đang đăng nhập.

## Giao diện
GridView lịch **của bác sĩ này**: ngày giờ, bệnh nhân, dịch vụ, trạng thái (UCStatusBadge), ghi chú, nút thao tác theo trạng thái.
- Tìm: `txtSearch` tên bệnh nhân (`Contains`). Lọc: `txtDate` (ngày) + `ddlStatus` (Tất cả/4 trạng thái). Sắp xếp theo ngày giờ, bấm tiêu đề cột **đổi chiều** (`AllowSorting`, lưu hướng trong ViewState).
- `AllowPaging`, `PageSize=10`, `PageIndexChanging`. Bộ lọc + trang giữ bằng `ViewState` (một đối tượng/chuỗi, đặc tả mục 12).
- Nút "Lọc" đặt lại trang về 0.

## Thao tác (CommandName + CommandArgument = AppointmentId; luôn tải lại lịch với điều kiện `DoctorId == doctorId` – BR-08)
- **Xác nhận**: chỉ Pending → Confirmed (BR-07).
- **Hoàn tất**: chỉ Confirmed; **phải có bệnh án** và **không còn lượt PendingReview** (BR-09); đặt `MedicalRecords.IsLocked = true` và Status = Completed (BR-12).
- **Hủy**: Pending/Confirmed và **chưa có bệnh án** (BR-26); **bắt buộc nhập lý do** (BR-10): dùng ô `txtCancelReason` + RequiredFieldValidator (ValidationGroup riêng) hoặc panel nhập lý do; ghi `CancelReason`, `CancelledBy = "Doctor"`.
- Link "Khám/Bệnh án" → `FrmRecord.aspx?appointmentId=` cho lịch Confirmed/Completed.
- Nút chỉ hiện khi hợp lệ, **nhưng server vẫn kiểm lại** mọi điều kiện.
- Sau thao tác: `lblMsg` + nạp lại lưới giữ nguyên bộ lọc.

## Test (T7, T8, T11)
Bác sĩ khác không thao tác được lịch không phải của mình; hoàn tất khi còn PendingReview bị chặn; hủy lịch đã có bệnh án bị từ chối; hủy không lý do báo lỗi.
