# T01 – FrmBookAppointment (đặt lịch)

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 4 (bước 2), 6, 8 (BR-05, 06, 07, 18, 21, 29).
Vai trò: **Patient**. Đây là trang lõi của luồng demo.

## Giao diện
- Nhận `?doctorId=` (QueryString). Không có/không hợp lệ/bác sĩ bị khóa (`Doctors.Users.IsLocked`) → thông báo + link về `FrmDoctorList`.
- Hiện thông tin bác sĩ (tên, khoa, chuyên khoa) bằng `Label` (đã mã hóa).
- `ddlService`: chỉ dịch vụ `IsActive = true` (BR-29), hiện "Tên – giá" (định dạng tiền VND). Nạp trong `!IsPostBack`.
- `txtDate` (TextBox type=date), `ddlTime` (DropDownList **sinh bằng code**): 08:00–11:30 và 13:30–16:30, bước 30 phút. Khi đổi ngày (AutoPostBack) → nạp lại `ddlTime`, **loại các khung đã có lịch của bác sĩ đó** (Status <> Cancelled) và (nên) khung bệnh nhân này đã bận. Hàm tách riêng để dùng làm giải thuật "khung giờ trống" trong báo cáo 2.4.
- `txtNotes` ghi chú (tùy chọn, giới hạn độ dài khớp cột `Notes`).
- Nút "Đặt lịch" + `lblMsg` + `ValidationSummary`.

## Validation (đặc tả mục 12)
- RequiredFieldValidator cho ngày, giờ, dịch vụ.
- **CustomValidator**: thời điểm (ngày + giờ) phải **sau `DateTime.Now`** và đúng khung 30 phút (phút 0 hoặc 30) và nằm trong danh sách khung cho phép. Có hàm server (`ServerValidate`); client script tùy chọn.
- Server luôn kiểm lại `Page.IsValid` **và** kiểm lại toàn bộ (không tin dữ liệu form: dịch vụ vẫn IsActive, bác sĩ chưa khóa).

## Lưu
- Kiểm tra trùng trong code (BR-06): bác sĩ + giờ, và bệnh nhân + giờ (khác Cancelled).
- Tạo `Appointment` Status = `Pending`, `PatientId` lấy từ người đang đăng nhập (`Session["User"]` là `int UserId`; lấy `_contextDB.Patients.First(p => p.UserId == userId)`), `ServiceId`, `ScheduledAt`.
- `SaveChanges()` bọc `try/catch (DbUpdateException)` → "Khung giờ vừa có người đặt" (BR-21), nạp lại `ddlTime`. Các lỗi khác: thông báo chung, không lộ chi tiết.
- Thành công: thông báo + chuyển `FrmMyAppointments.aspx` (nếu trang chưa tồn tại thì chỉ hiện thông báo và link).

## Test (T5, T6, T18)
Giờ quá khứ / sai khung bị chặn; hai người đặt cùng giờ → người sau bị từ chối; dịch vụ ẩn không hiện và POST giả cũng bị chặn; Doctor/Admin vào trang → `FrmAccessDenied`.
