# Checklist kiểm thử thủ công (T1–T25)

> Đã đối chiếu với `Database/script.sql` (ClinicDB, đặc tả v2.2).
> **Kết quả chạy kiểm thử ngày 20/12/2026: 25/25 Đạt.** Ảnh chụp nằm trong `docs/KiemThu/`.

## 1. Tài khoản demo (`Database/script.sql`)

**Mật khẩu chung của TẤT CẢ tài khoản demo:** `123456` (lưu dạng SHA256 có salt riêng từng tài khoản).

Quy mô dữ liệu mẫu: **38** tài khoản, **8** khoa, **24** dịch vụ, **12** bác sĩ, **25** bệnh nhân, **88** lịch hẹn, **52** bệnh án, **16** lượt chẩn đoán AI, **8** tin tức.

### Các tài khoản dùng chính trong checklist

| Vai trò | Email | Họ tên | Mã | Dữ liệu mẫu liên quan |
| --- | --- | --- | --- | --- |
| **Admin** | `admin@gmail.com` | Quản trị viên | `UserId = 1` | Tác giả 8 tin tức mẫu |
| **Doctor** | `nguyenvanan@gmail.com` | BS. Nguyễn Văn An | `DoctorId = 1`, Nội tổng quát | Lịch #1 (`Completed`, bệnh án khóa); **#3 (`Confirmed`, bệnh án chưa khóa, có 3 lượt `PendingReview`)**; #82 (`Confirmed`, 06/01/2027 08:00) |
| **Doctor** | `tranthibinh@gmail.com` | BS. Trần Thị Bình | `DoctorId = 2`, Tim mạch | #5 (`Confirmed`, bệnh án chưa khóa, chưa có ảnh); #75 và #87 (`Confirmed`, bệnh án chưa khóa, mỗi lịch có 1 lượt `Approved`); #88 (`Pending`) |
| **Doctor** | `leminhchau@gmail.com` | BS. Lê Minh Châu | `DoctorId = 3`, Chẩn đoán hình ảnh | **#2 (`Completed`, bệnh án khóa, 1 `Approved` + 1 `Rejected`)**; #68, #80 (`Confirmed`, tương lai) |
| **Doctor** | `phamquocdung@gmail.com` | BS. Phạm Quốc Dũng | `DoctorId = 4`, X-quang lồng ngực | #8 (`Confirmed`, chưa có bệnh án); #73 (`Pending`, 28/12/2026) |
| **Patient** | `vothilan@gmail.com` | Võ Thị Lan | `PatientId = 1` | #1, #35, #60 `Completed`; #6, #85, #86 `Cancelled` (System); #87 `Confirmed`; #88 `Pending` |
| **Patient** | `dovanhung@gmail.com` | Đỗ Văn Hùng | `PatientId = 2` | **#2 `Completed` (1 `Approved` + 1 `Rejected`)**; #7, #28 `Cancelled`; #53 `Completed`; **#78 `Confirmed` (02/01/2027, chưa có bệnh án)** |
| **Patient** | `huynhthimai@gmail.com` | Huỳnh Thị Mai | `PatientId = 3` | **#3 `Confirmed` (có bệnh án)**; #8 `Confirmed`; #21 `Completed`; #46 `Cancelled`; #71 `Pending` (26/12/2026) |
| **Patient** | `lamquockhanh@gmail.com` | Lâm Quốc Khánh | `PatientId = 4` | #4, #14, #39 `Completed`; #9, #64 `Cancelled`; **không có lịch tương lai** |
| **Patient** | `truongngocyen@gmail.com` | Trương Ngọc Yến | `PatientId = 5` | #5 `Confirmed` (có bệnh án); #10, #32, #57 `Completed`; #82 `Confirmed` (06/01/2027) |

### Các tài khoản còn lại (dùng khi cần thêm dữ liệu)

- **Bác sĩ:** `hoangthingoc@gmail.com` (DoctorId 5, Nhi tổng quát), `dangminhtuan@gmail.com` (6, Hô hấp nhi), `buithanhha@gmail.com` (7, Tai mũi họng), `vuquanghuy@gmail.com` (8, Da liễu), `ngothithu@gmail.com` (9, Nhãn khoa), `lyhoangnam@gmail.com` (10, Xét nghiệm), `phanthihong@gmail.com` (11, Tim mạch, Tăng huyết áp), `dinhvanphuc@gmail.com` (12, Nội tiết).
- **Bệnh nhân (PatientId 6–25):** `nguyenthihoa@gmail.com`, `tranvanlong@gmail.com`, `lethithao@gmail.com`, `phamminhtam@gmail.com`, `hothikimngan@gmail.com`, `duongvanthinh@gmail.com`, `caothibich@gmail.com`, `maiquocviet@gmail.com`, `tathiphuong@gmail.com`, `luongvanduc@gmail.com`, `chauthidiem@gmail.com`, `nguyenhuuphuoc@gmail.com`, `vothicamtu@gmail.com`, `doanminhkhoa@gmail.com`, `trinhthianh@gmail.com`, `lamvansang@gmail.com`, `quachthinhan@gmail.com`, `thaibaolong@gmail.com`, `kimthixuan@gmail.com`, `havanthanh@gmail.com`.

### Dữ liệu mẫu khác

- **8 khoa:** Nội tổng quát, Tim mạch, Chẩn đoán hình ảnh, Nhi khoa, Tai mũi họng, Da liễu, Mắt, Xét nghiệm. **Khoa nào cũng đang có bác sĩ.**
- **24 dịch vụ**, trong đó chỉ dịch vụ #5 `Khám da liễu (tạm ẩn)` có `IsActive = 0` (còn 23 dịch vụ hiển thị). Các dịch vụ **chưa có lịch hẹn** (xóa được): #7, #14, #16–#24; dịch vụ #5 cũng chưa có lịch. Dịch vụ #1 `Khám tổng quát` đã có nhiều lịch.
- **Lịch hẹn (88):** 48 `Completed`, 13 `Confirmed`, 10 `Pending`, 17 `Cancelled`.
- **Bệnh án (52):** 48 đã khóa; 4 chưa khóa là bệnh án của lịch **#3, #5, #75, #87**.
- **Lượt chẩn đoán (16):** 12 `Approved`, 1 `Rejected` (lịch #2), 3 `PendingReview` (lịch #3).
- **Ảnh mẫu:** `~/Uploads/X-Ray1.png` … `X-Ray5.png`; ảnh bác sĩ tải lên lưu ở `~/Uploads/xray/<mã>.png`.
- **8 tin tức** mẫu do Admin đăng.

> **Lưu ý về ngày:** `script.sql` ghi cứng ngày hẹn. Tính đến ngày test (20/12/2026), chỉ các lịch **#65–#82** (từ 21/12/2026 trở đi) còn là tương lai. Các lịch `Pending`/`Confirmed` ngày 14–18/12/2026 (#3, #5, #8, #83, #84, #87, #88) đã qua ngày; kịch bản T8, T11 vẫn làm được vì không phụ thuộc ngày.

---

## 2. Cách cài đặt và chạy bằng IIS Express

1. **Cài lại CSDL từ `Database/script.sql`:**
   - Mở SQL Server Management Studio (SSMS), kết nối vào SQL Server (2016+).
   - Mở file `Database/script.sql` và bấm **Execute (`F5`)**. Script xóa (nếu đã có) và tạo lại CSDL `ClinicDB` kèm dữ liệu mẫu; có thể chạy lại nhiều lần để reset sạch dữ liệu. Câu kiểm tra cuối script phải trả về: `38, 8, 24, 12, 25, 88, 52, 16, 8`.
2. **Tạo file chuỗi kết nối thật:**
   - Chép `WebsiteYTe/WebsiteYTe/ConnectionStrings.config.example` (hoặc `ConnectionStrings.config.example` ở gốc repo) thành `WebsiteYTe/WebsiteYTe/ConnectionStrings.config` (cùng thư mục với `Web.config`).
   - Sửa `Data Source` thành tên SQL Server trên máy bạn (ví dụ `.\SQLEXPRESS` hoặc `TEN_MAY\SQLEXPRESS`).
3. **Mở và chạy bằng IIS Express:**
   - Mở `WebsiteYTe/WebsiteYTe.slnx` bằng Visual Studio (2019+).
   - Build Solution (`Ctrl+Shift+B`), sau đó bấm **IIS Express (`F5` hoặc `Ctrl+F5`)** (bắt đầu từ `Login.aspx` hoặc `Default.aspx`).

### Thứ tự nên làm để các ca không ảnh hưởng nhau

- Các ca **làm thay đổi dữ liệu**: T14 (khóa tài khoản, hủy lịch), T21 (khóa đăng nhập), T25 (thêm ảnh vào lịch #3), T20 (thêm tin). Làm các ca chỉ xem (T1–T13, T15–T19, T22–T24) **trước**, hoặc chạy lại `script.sql` sau mỗi ca thay đổi.
- Mở khóa nhanh khi bị kẹt (chạy trong SSMS, CSDL `ClinicDB`):
  `UPDATE Users SET IsLocked = 0, FailedLoginCount = 0, LockoutUntil = NULL;`

### Tóm tắt luồng demo chính 8 bước (mục 4 đặc tả)
1. **Patient** đăng ký (`Register.aspx`) và đăng nhập (`Login.aspx`).
2. **Patient** chọn bác sĩ (`FrmDoctorList.aspx`) → chọn dịch vụ, ngày, khung giờ 30 phút tương lai → đặt lịch (`FrmBookAppointment.aspx`) → tạo lịch `Pending`.
3. **Doctor** xác nhận lịch (`FrmDoctorAppointments.aspx`) → `Confirmed`.
4. **Doctor** mở `FrmRecord.aspx?appointmentId=...` tạo bệnh án.
5. **Doctor** chọn ảnh X-quang (`.jpg`/`.png` ≤ 10 MB) → tải lên → xem trước → bấm **Phân tích AI** → tạo lượt `PendingReview`.
6. **Doctor** nhập kết luận → **Duyệt** (`Approved`), hoặc nhập lý do → **Bác bỏ** (`Rejected`).
7. **Doctor** quay lại `FrmDoctorAppointments.aspx` bấm **Hoàn tất** (khi đã có bệnh án và không còn lượt `PendingReview`) → lịch `Completed`, bệnh án khóa (`IsLocked = true`).
8. **Patient** mở `FrmMyRecords.aspx` xem bệnh án của mình (chỉ thấy lịch `Completed` và lượt `Approved`).

---

## 3. Danh sách kịch bản kiểm thử (T1–T25)

### T1 — Đăng ký email đã có
- **Các bước làm trên giao diện:**
  1. Mở `Register.aspx`.
  2. Nhập họ tên bất kỳ, Email đã tồn tại (ví dụ `vothilan@gmail.com`), mật khẩu và xác nhận mật khẩu hợp lệ (≥ 6 ký tự).
  3. Bấm nút **Đăng ký**.
- **Kết quả mong đợi:** Báo trùng email, không tạo tài khoản mới (cột `Email` có ràng buộc `UNIQUE`).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Báo trùng email, không tạo tài khoản mới.
- **Tên file ảnh chụp:** T01_Dat.png

### T2 — Đăng nhập sai mật khẩu
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`.
  2. Nhập email hợp lệ (`vothilan@gmail.com`) và mật khẩu sai (ví dụ `sai123`).
  3. Bấm nút **Đăng nhập**.
- **Kết quả mong đợi:** Báo lỗi, không vào được hệ thống.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Báo lỗi, không vào được hệ thống.
- **Tên file ảnh chụp:** T02_Dat.png

### T3 — Chưa đăng nhập mở thẳng `FrmRecord.aspx`
- **Các bước làm trên giao diện:**
  1. Đảm bảo chưa đăng nhập (hoặc đã đăng xuất).
  2. Gõ trực tiếp URL `FrmRecord.aspx?appointmentId=3` trên thanh địa chỉ.
- **Kết quả mong đợi:** Chuyển về `Login.aspx`.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Tự chuyển về Login.aspx.
- **Tên file ảnh chụp:** T03_1_Dat.png (trước khi Enter), T03_2_Dat.png (về Login.aspx)

### T4 — Đăng nhập Patient, gõ URL trang Admin
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng `vothilan@gmail.com` / `123456`.
  2. Gõ trực tiếp URL `FrmAdminUsers.aspx` trên thanh địa chỉ.
- **Kết quả mong đợi:** Theo bảng mục 11 đặc tả: `Về Login.aspx` *(lưu ý đối chiếu mục 6 và T24 của cùng đặc tả v2.2: đã đăng nhập nhưng sai vai trò chuyển sang `FrmAccessDenied.aspx`; ghi nhận hành vi thực tế)*.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Hiện FrmAccessDenied.aspx (đúng mục 6 đặc tả). Bảng mục 11 ghi Login.aspx nên đặc tả có chỗ lệch.
- **Tên file ảnh chụp:** T04_1_Dat.png (trước Enter), T04_2_Dat.png (sau Enter)

### T5 — Đặt lịch giờ quá khứ / sai khung giờ
- **Các bước làm trên giao diện:**
  1. Đăng nhập `vothilan@gmail.com` / `123456`, vào `FrmDoctorList.aspx` → **Đặt lịch** một bác sĩ (`FrmBookAppointment.aspx?doctorId=1`).
  2. Chọn dịch vụ đang hoạt động, chọn ngày trong quá khứ (hoặc sửa giá trị ngày/giờ không thuộc khung 30 phút hợp lệ trong tương lai; nếu `ddlTime` không hiện giờ quá khứ thì ghi nhận hành vi đó).
  3. Bấm **Đặt lịch**.
- **Kết quả mong đợi:** Bị chặn, có thông báo lỗi.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Chọn ngày quá khứ thì ddlTime không hiện giờ nào, không đặt được lịch.
- **Tên file ảnh chụp:** T05_Dat.png

### T6 — Hai bệnh nhân đặt cùng bác sĩ, cùng giờ
- **Các bước làm trên giao diện:**
  1. Đăng nhập Patient thứ nhất (`vothilan@gmail.com`), mở `FrmBookAppointment.aspx?doctorId=1` ở một trình duyệt; đăng nhập Patient thứ hai (`dovanhung@gmail.com`) mở cùng bác sĩ, cùng ngày, cùng khung giờ ở trình duyệt/cửa sổ ẩn danh khác.
  2. Patient thứ nhất bấm **Đặt lịch** thành công; ngay sau đó Patient thứ hai bấm **Đặt lịch** vào đúng khung giờ đó.
  3. *(Cách nhanh bằng dữ liệu sẵn có)*: đăng nhập `dovanhung@gmail.com`, đặt bác sĩ 1 vào **06/01/2027 08:00** (đã có lịch #82 của bệnh nhân khác). Nếu form đã ẩn giờ bận thì ghi nhận vào ô Ghi chú.
- **Kết quả mong đợi:** Người thứ hai bị từ chối (BR-06, BR-21) và có thông báo khung giờ đã có người đặt. CSDL có chỉ mục duy nhất `UX_Appt_Doctor_Slot` (bác sĩ + giờ, chỉ tính lịch chưa hủy) chặn trùng.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Hai cửa sổ chụp chia đôi màn hình trong một ảnh. Người thứ hai bị từ chối đúng mong đợi. Ca này tạo thêm 1 lịch thật của Lan (bác sĩ 1, 07/01/2027 09:00).
- **Tên file ảnh chụp:** T06_Dat.png

### T7 — Doctor khác mở lịch không phải của mình bằng `?id=`
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng `tranthibinh@gmail.com` / `123456` (DoctorId 2).
  2. Gõ URL `FrmRecord.aspx?appointmentId=3` (lịch #3 thuộc `nguyenvanan@gmail.com`, DoctorId 1).
- **Kết quả mong đợi:** Hiển thị thông báo "Không tìm thấy" (không mở được bệnh án của bác sĩ khác).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Hiện thông báo "Không tìm thấy", không mở được bệnh án của bác sĩ khác.
- **Tên file ảnh chụp:** T07_Dat.png

### T8 — Hoàn tất lịch khi còn lượt `PendingReview`
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng `nguyenvanan@gmail.com` / `123456` (lịch #3 `Confirmed`, đã có bệnh án và còn **3** lượt `PendingReview`).
  2. Mở `FrmDoctorAppointments.aspx`, tại dòng lịch #3 bấm **Hoàn tất**.
- **Kết quả mong đợi:** Bị chặn hoàn tất (BR-09), có thông báo còn lượt chẩn đoán đang chờ duyệt.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Bị chặn hoàn tất, có thông báo còn lượt chẩn đoán đang chờ duyệt. Lịch #3 vẫn Confirmed.
- **Tên file ảnh chụp:** T08_1_Dat.png (lịch #3 Confirmed), T08_2_Dat.png (thông báo chặn)

### T9 — Tải file `.exe` hoặc ảnh > 10 MB
- **Các bước làm trên giao diện:**
  1. Đăng nhập `nguyenvanan@gmail.com`, mở `FrmRecord.aspx?appointmentId=3`.
  2. Ở khung tải ảnh X-quang, chọn một file `.exe` hoặc một file ảnh dung lượng > 10 MB.
  3. Bấm **Tải ảnh lên**.
- **Kết quả mong đợi:** Bị chặn (BR-14), hiển thị thông báo từ chối, không lưu file và không tạo lượt chẩn đoán (lịch #3 vẫn còn đúng 3 lượt).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Cả file .exe và ảnh > 10 MB đều bị từ chối. Ảnh lớn hơn 15 MB bị IIS chặn bằng trang HTTP 413.1 (maxAllowedContentLength 15 MB); ảnh 10–15 MB bị ứng dụng chặn bằng thông báo. Lịch #3 vẫn còn 3 lượt.
- **Tên file ảnh chụp:** T09_1_Dat.png (.exe), T09_2_Dat.png (> 10 MB)

### T10 — Duyệt không nhập kết luận / bác bỏ không nhập lý do
- **Các bước làm trên giao diện:**
  1. Đăng nhập `nguyenvanan@gmail.com`, mở `FrmRecord.aspx?appointmentId=3`.
  2. Ở bảng lượt chẩn đoán, bấm **Chọn để duyệt** trên một lượt `PendingReview` (có 3 lượt).
  3. Để trống ô **Kết luận bác sĩ** rồi bấm **Duyệt**; sau đó để trống ô **Lý do bác bỏ** rồi bấm **Bác bỏ**.
- **Kết quả mong đợi:** Validator báo lỗi bắt buộc nhập kết luận khi duyệt / lý do khi bác bỏ, không lưu trạng thái (CSDL cũng có `CK_Scan_Review` chặn `Approved` thiếu kết luận và `Rejected` thiếu lý do).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Validator báo bắt buộc nhập kết luận khi Duyệt và lý do khi Bác bỏ, không lưu trạng thái. Lần đầu gặp lỗi 413 do ô FileUpload còn giữ file lớn của T9; tải lại trang sạch thì hết.
- **Tên file ảnh chụp:** T10_1_Dat.png (Duyệt), T10_2_Dat.png (Bác bỏ)

### T11 — Hủy lịch đã có bệnh án
- **Các bước làm trên giao diện:**
  1. Đăng nhập Doctor `nguyenvanan@gmail.com` vào `FrmDoctorAppointments.aspx`, **hoặc** Patient `huynhthimai@gmail.com` vào `FrmMyAppointments.aspx`, với lịch #3 (`Confirmed`, đã có bệnh án).
  2. Kiểm tra nút **Hủy** trên dòng lịch #3 (hoặc thử gửi thao tác hủy nếu nút còn hiển thị).
  3. *(Có thể thử thêm)*: lịch #87 (`vothilan@gmail.com` hoặc `tranthibinh@gmail.com`) cũng là lịch `Confirmed` đã có bệnh án.
- **Kết quả mong đợi:** Bị từ chối hủy (BR-26); nút hủy bị ẩn hoặc máy chủ từ chối với thông báo không thể hủy lịch đã có bệnh án.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Nút Hủy ẩn ở lịch #3 cả bên bác sĩ lẫn bệnh nhân. Lịch #71 (Pending, chưa có bệnh án) vẫn còn nút Hủy.
- **Tên file ảnh chụp:** T11_1_Dat.png (bác sĩ), T11_2_Dat.png (bệnh nhân Mai, có cả #3 và #71)

### T12 — Sau `Completed`: sửa bệnh án
- **Các bước làm trên giao diện:**
  1. Đăng nhập `nguyenvanan@gmail.com` (lịch #1 `Completed`) hoặc `leminhchau@gmail.com` (lịch #2 `Completed`).
  2. Mở `FrmRecord.aspx?appointmentId=1` (hoặc `2`).
- **Kết quả mong đợi:** Trang ở chế độ chỉ đọc (BR-12): ẩn/vô hiệu hóa form sửa bệnh án, upload ảnh và duyệt lượt chẩn đoán (bệnh án này có `IsLocked = 1`).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Lịch #1 và #2 ở chế độ chỉ đọc.
- **Tên file ảnh chụp:** T12_1_Dat.png (lịch #1), T12_2_Dat.png (lịch #2)

### T13 — Bệnh nhân xem bệnh án có lượt `Rejected` / `PendingReview`
- **Các bước làm trên giao diện:**
  1. Đăng nhập Patient `dovanhung@gmail.com` / `123456` (lịch #2 `Completed` có 1 lượt `Approved` và 1 lượt `Rejected`).
  2. Mở `FrmMyRecords.aspx`.
  3. Đăng xuất, đăng nhập `huynhthimai@gmail.com` (lịch #3 còn 3 lượt `PendingReview`, lịch chưa `Completed`), mở `FrmMyRecords.aspx`.
- **Kết quả mong đợi:** Bệnh nhân Hùng chỉ thấy lượt `Approved` của lịch #2, không thấy lượt `Rejected` (BR-17). Bệnh nhân Mai không thấy bệnh án/lượt chẩn đoán của lịch #3 (chưa `Completed`, các lượt còn `PendingReview`).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Hùng chỉ thấy lượt Approved, không thấy Rejected; Mai không thấy lượt nào của lịch #3.
- **Tên file ảnh chụp:** T13_1_Dat.png (Hùng), T13_2_Dat.png (Mai)

### T14 — Admin khóa bệnh nhân đang có lịch tương lai chưa có bệnh án
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@gmail.com` / `123456`), mở `FrmAdminUsers.aspx`.
  2. Tìm bệnh nhân **Đỗ Văn Hùng** (`dovanhung@gmail.com`): có lịch #78 `Confirmed` ngày 02/01/2027, chưa có bệnh án.
  3. Bấm **Khóa** tài khoản đó.
  4. Kiểm tra lịch #78: lịch này thuộc DoctorId 5 nên đăng nhập `hoangthingoc@gmail.com` và mở `FrmDoctorAppointments.aspx` (hoặc xem trực tiếp bảng `Appointments` trong SSMS).
  5. *(Tùy chọn, ca có bệnh án)*: khóa `nguyenthihoa@gmail.com` (PatientId 6); lịch #75 đã có bệnh án phải **giữ nguyên `Confirmed`**.
- **Kết quả mong đợi:** Lịch tương lai chưa có bệnh án (#78) tự động chuyển sang `Cancelled` với `CancelledBy = System` (BR-04) và lý do "Tài khoản bị khóa bởi quản trị viên." (giống lịch #6, #85, #86 trong dữ liệu mẫu).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Khóa Đỗ Văn Hùng thì lịch #78 tự chuyển Cancelled, CancelledBy = System. Đã mở khóa lại tài khoản sau ca này. Làm sau T16 để không lệch số liệu thống kê.
- **Tên file ảnh chụp:** T14_1_Dat.png (trước khóa), T14_2_Dat.png (khóa tài khoản), T14_3_Dat.png (sau khóa)

### T15 — Admin xóa khoa còn bác sĩ
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@gmail.com`), mở `FrmAdminDepartments.aspx`.
  2. Bấm **Xóa** ở một khoa bất kỳ (cả **8** khoa trong `script.sql` đều đang có bác sĩ, ví dụ `Tim mạch` có 2 bác sĩ).
- **Kết quả mong đợi:** Bị chặn xóa, có thông báo không thể xóa khoa đang có bác sĩ (BR-27).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Xóa khoa còn bác sĩ bị chặn, có thông báo. Danh sách vẫn đủ 8 khoa.
- **Tên file ảnh chụp:** T15_1_Dat.png (danh sách khoa), T15_2_Dat.png (thông báo chặn)

### T16 — Admin xem thống kê
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@gmail.com`), mở `FrmAdminStats.aspx`.
- **Kết quả mong đợi:** Hiển thị đúng 4 bảng/chỉ số tổng hợp và không có tên hay thông tin cá nhân bệnh nhân. Với dữ liệu mẫu **chưa test thay đổi** thì số liệu phải khớp:
  - Lịch theo trạng thái: `Completed` 48, `Confirmed` 13, `Pending` 10, `Cancelled` 17 (tổng 88).
  - Lượt chẩn đoán theo trạng thái: `Approved` 12, `Rejected` 1, `PendingReview` 3 (tổng 16).
  - Bác sĩ theo khoa: Nội tổng quát 2, Tim mạch 2, Chẩn đoán hình ảnh 2, Nhi khoa 2, Tai mũi họng 1, Da liễu 1, Mắt 1, Xét nghiệm 1 (tổng 12).
  - Lịch theo ngày: đối chiếu với `SELECT CAST(ScheduledAt AS DATE), COUNT(*) FROM Appointments GROUP BY CAST(ScheduledAt AS DATE)`.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Đủ 4 bảng, số liệu khớp (tính thêm 1 lịch Pending ở T6: tổng 89 lịch, Pending 11), không lộ thông tin cá nhân bệnh nhân.
- **Tên file ảnh chụp:** T16_1_Dat.png, T16_2_Dat.png (nếu trang dài)

### T17 — Khách chưa đăng nhập mở `FrmNews`, `FrmServices`, `FrmGioiThieu`
- **Các bước làm trên giao diện:**
  1. Đảm bảo chưa đăng nhập.
  2. Lần lượt mở `FrmNews.aspx` (8 tin mẫu), `FrmServices.aspx`, `FrmGioiThieu.aspx`.
- **Kết quả mong đợi:** Xem được bình thường, không bị đẩy về `Login.aspx` (BR-30).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Cả ba trang xem được, không bị đẩy về Login.aspx.
- **Tên file ảnh chụp:** T17_1_Dat.png (FrmNews), T17_2_Dat.png (FrmServices), T17_3_Dat.png (FrmGioiThieu)

### T18 — Đặt lịch với dịch vụ đã ẩn; Admin xóa dịch vụ đã có lịch
- **Các bước làm trên giao diện:**
  1. Đăng nhập `vothilan@gmail.com`, mở `FrmBookAppointment.aspx?doctorId=1`, kiểm tra `ddlService`: dịch vụ #5 `Khám da liễu (tạm ẩn)` (`IsActive = 0`) không xuất hiện (danh sách có 23 dịch vụ; `Khám da liễu` #8 vẫn hiện).
  2. Đăng nhập Admin (`admin@gmail.com`), mở `FrmAdminServices.aspx`, bấm **Xóa** dịch vụ `Khám tổng quát` (đã có nhiều lịch hẹn).
  3. *(Đối chứng)*: bấm **Xóa** dịch vụ chưa có lịch, ví dụ `Tư vấn tâm lý` (#19), phải xóa được; ca này làm đổi dữ liệu nên để cuối hoặc chạy lại script.
- **Kết quả mong đợi:** Dịch vụ ẩn không đặt lịch được; xóa dịch vụ đã có lịch bị chặn và gợi ý ẩn thay vì xóa (BR-29).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Danh sách dịch vụ không có dịch vụ tạm ẩn. Xóa "Khám tổng quát" bị chặn, có thông báo. Không làm phần đối chứng xóa dịch vụ chưa có lịch.
- **Tên file ảnh chụp:** T18_1_Dat.png (danh sách dịch vụ), T18_2_Dat.png (thông báo chặn xóa)

### T19 — Ô đăng nhập nhập `' OR 1=1 --` làm email (SQL Injection)
- **Chuỗi thử nghiệm cần nhập:**
  - Ô Email: `' OR 1=1 --`
  - Ô Mật khẩu: `123456`
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`.
  2. Nhập đúng chuỗi thử nghiệm trên và bấm **Đăng nhập**.
- **Kết quả mong đợi:** Đăng nhập thất bại, không phát sinh lỗi SQL hay ngoại lệ hệ thống (BR-35).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Đăng nhập thất bại, không có lỗi SQL hay ngoại lệ hệ thống.
- **Tên file ảnh chụp:** T19_Dat.png

### T20 — Admin đăng tin tức có nội dung `<script>alert(1)</script>` (XSS)
- **Chuỗi thử nghiệm cần nhập:**
  - Ô Nội dung (`FrmAdminNews.aspx`): `<script>alert(1)</script>` (tiêu đề/tóm tắt nhập chữ thường, ví dụ `Tin thử XSS`)
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@gmail.com`), mở `FrmAdminNews.aspx`.
  2. Nhập tiêu đề hợp lệ và `<script>alert(1)</script>` vào ô nội dung, bấm **Lưu tin**.
  3. Mở `FrmNews.aspx` và `FrmNewsDetail.aspx?id=...` để xem tin vừa đăng (hoặc ghi nhận nếu `ValidateRequest` chặn ngay lúc gửi biểu mẫu).
- **Kết quả mong đợi:** Hiển thị thành chữ `<script>alert(1)</script>`, không chạy hộp thoại `alert(1)` (BR-35). *(Nếu `ValidateRequest` mặc định của ASP.NET chặn ngay khi gửi form có `<script>`, ghi nhận hành vi thực tế vào ô Ghi chú.)*
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** ASP.NET ValidateRequest chặn ngay khi lưu (HttpRequestValidationException, ô txtContent): không lưu tin, không chạy script alert(1). Lớp hiển thị chưa kiểm tra vì tin không vào CSDL.
- **Tên file ảnh chụp:** T20_Dat.png

### T21 — Đăng nhập sai mật khẩu 5 lần liên tiếp (Khóa tạm 5 phút)
- **Chuỗi thử nghiệm cần nhập:**
  - Ô Email: `truongngocyen@gmail.com`
  - Ô Mật khẩu sai (lặp 5 lần): `sai123`
  - Sau đó thử lại với mật khẩu đúng: `123456`
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`.
  2. Nhập email trên và mật khẩu sai rồi bấm **Đăng nhập**, lặp đủ **5 lần liên tiếp**.
  3. Lần thứ 6 (trong vòng 5 phút), thử đăng nhập lại với mật khẩu đúng `123456`.
  4. Chờ hết 5 phút, đăng nhập lại với `123456`.
- **Kết quả mong đợi:** Bị khóa 5 phút với thông báo rõ (BR-33; ghi vào `Users.FailedLoginCount` và `Users.LockoutUntil`); trong thời gian khóa không vào được kể cả khi nhập đúng mật khẩu; hết 5 phút đăng nhập lại bình thường.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Sau 5 lần sai bị khóa tạm, nhập đúng mật khẩu trong thời gian khóa vẫn bị từ chối; hết 5 phút đăng nhập lại được.
- **Tên file ảnh chụp:** (ghi đúng tên các ảnh T21 đã chụp, ví dụ T21_1_Dat.png, T21_2_Dat.png, T21_3_Dat.png)

### T22 — Tải file `.exe` đổi tên thành `.png` (Upload giả mạo)
- **Chuỗi / tệp thử nghiệm cần nhập:**
  - Tạo bản sao một file `.exe` bất kỳ (chữ ký đầu `MZ`, tức `4D 5A`) và đổi đuôi thành `.png` (ví dụ `gia_mao.png`).
- **Các bước làm trên giao diện:**
  1. Đăng nhập `nguyenvanan@gmail.com`, mở `FrmRecord.aspx?appointmentId=3`.
  2. Chọn file `gia_mao.png` ở `FileUpload` và bấm **Tải ảnh lên**.
- **Kết quả mong đợi:** Bị chặn nhờ kiểm tra chữ ký file (`89 50 4E 47` với PNG / `FF D8 FF` với JPG, BR-14), hiển thị thông báo lỗi định dạng; lịch #3 vẫn còn 3 lượt chẩn đoán.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Bị chặn nhờ kiểm tra chữ ký file, có thông báo lỗi định dạng. Chỉ chụp ảnh thông báo.
- **Tên file ảnh chụp:** T22_Dat.png

### T23 — Tick "Ghi nhớ email", đóng và mở lại trình duyệt
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`, nhập `vothilan@gmail.com` và mật khẩu `123456`, tick ô **Ghi nhớ email**, bấm **Đăng nhập**.
  2. Đóng hoàn toàn trình duyệt, mở lại và truy cập `Login.aspx` (hoặc đăng xuất về `Login.aspx`).
- **Kết quả mong đợi:** Ô Email tự điền `vothilan@gmail.com`, ô mật khẩu trống (BR-32).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Ô Email tự điền vothilan@gmail.com, ô mật khẩu trống.
- **Tên file ảnh chụp:** T23_1_Dat.png (lúc tick), T23_2_Dat.png (sau khi mở lại trình duyệt)

### T24 — Patient đã đăng nhập mở trang của Admin
- **Các bước làm trên giao diện:**
  1. Đăng nhập `vothilan@gmail.com` / `123456`.
  2. Mở trực tiếp URL `FrmAdminUsers.aspx` hoặc `FrmAdminStats.aspx`.
- **Kết quả mong đợi:** Chuyển sang trang `FrmAccessDenied.aspx` (BR-18).
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Cả FrmAdminUsers.aspx và FrmAdminStats.aspx đều chuyển sang FrmAccessDenied.aspx.
- **Tên file ảnh chụp:** T24_1_Dat.png (FrmAdminUsers), T24_2_Dat.png (FrmAdminStats)

### T25 — Mở site đã triển khai trên IIS, đăng nhập, tải ảnh X-quang
- **Các bước làm trên giao diện:**
  1. Triển khai site lên IIS (theo mục 15.2 đặc tả; cấp quyền ghi cho `IIS_IUSRS` trên thư mục `Uploads`), trỏ chuỗi kết nối tới `ClinicDB` vừa chạy `script.sql`.
  2. Mở site đã triển khai trên IIS, đăng nhập `nguyenvanan@gmail.com` / `123456`.
  3. Mở `FrmRecord.aspx?appointmentId=3` và tải lên một ảnh X-quang `.jpg`/`.png` hợp lệ (≤ 10 MB).
- **Kết quả mong đợi:** Site chạy bình thường, ảnh lưu được vào thư mục `Uploads/xray/` (tên file dạng mã ngẫu nhiên, giống các ảnh mẫu đã có) và hiển thị xem trước; lịch #3 có thêm lượt `PendingReview` thứ 4.
- **Đạt / Lỗi:** `[x] Đạt  [ ] Lỗi`
- **Ghi chú:** Chạy trên IIS (http://localhost, site ClinicWeb, pool ClinicPool, thư mục C:\inetpub\ClinicWeb). Lần đầu đăng nhập lỗi "Login failed for user 'clinic_app'" vì chạy lại script.sql đã xóa user clinic_app trong ClinicDB; đã cấp lại quyền (CREATE USER, db_datareader, db_datawriter) rồi test lại: đăng nhập, tải ảnh vào Uploads/xray/ thành công.
- **Tên file ảnh chụp:** (ghi đúng tên các ảnh T25 đã chụp, ví dụ T25_1_Dat.png, T25_2_Dat.png, T25_3_Dat.png)

---

## 4. Bảng tổng hợp kết quả kiểm thử

| Chỉ tiêu | Số lượng |
| --- | --- |
| Tổng số kịch bản | 25 |
| Số kịch bản **Đạt** | 25 / 25 |
| Số kịch bản **Lỗi** | 0 / 25 |

### Danh sách lỗi cần sửa

| STT | Mã kịch bản | Tên trang bị lỗi | Mô tả lỗi thực tế | Ảnh chụp / Ghi chú |
| --- | --- | --- | --- | --- |
| 1 | T25 | Login.aspx trên IIS | Lỗi cấu hình triển khai, không phải lỗi chức năng: "Login failed for user 'clinic_app'" do chạy lại script.sql đã xóa user clinic_app trong ClinicDB. | Đã khắc phục: cấp lại quyền cho clinic_app, test lại Đạt. Sau mỗi lần chạy script.sql phải chạy lại lệnh cấp quyền. |
| 2 | T9 | FrmRecord.aspx | Ảnh > 15 MB bị IIS chặn bằng trang HTTP 413.1, không qua thông báo của ứng dụng (vẫn từ chối file). | Ghi nhận, không phải lỗi chức năng. |
