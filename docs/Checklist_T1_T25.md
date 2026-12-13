# Checklist kiểm thử thủ công (T1–T25)

Tài liệu đối chiếu theo [Dacta_NghiepVu_BTL_v2.md](../Antigravity_GD2/AG/docs/Dacta_NghiepVu_BTL_v2.md) (mục 4 và mục 11) và dữ liệu mẫu trong [Database/script.sql](../Database/script.sql).

---

## 1. Tài khoản demo (`Database/script.sql`)

**Mật khẩu chung của TẤT CẢ tài khoản demo:** `123456`

| Vai trò | Email | Họ tên | Ghi chú dữ liệu mẫu (`script.sql`) |
| --- | --- | --- | --- |
| **Admin** | `admin@clinic.vn` | Quản trị viên | `UserId = 1`, tác giả 3 tin tức mẫu |
| **Doctor** | `bs1@clinic.vn` | BS. Nguyễn Văn An | `DoctorId = 1`, khoa Nội tổng quát (`CCHN-0001`); có lịch #3 (`Confirmed`) đã có bệnh án chưa khóa + lượt `PendingReview` |
| **Doctor** | `bs2@clinic.vn` | BS. Trần Thị Bình | `DoctorId = 2`, khoa Tim mạch (`CCHN-0002`); có lịch #4 (`Pending`, tương lai) và #5 (`Confirmed`, tương lai) |
| **Doctor** | `bs3@clinic.vn` | BS. Lê Minh Châu | `DoctorId = 3`, khoa Chẩn đoán hình ảnh (`CCHN-0003`); có lịch #2 (`Completed`, bệnh án khóa có 1 `Approved` + 1 `Rejected`) |
| **Doctor** | `bs4@clinic.vn` | BS. Phạm Quốc Dũng | `DoctorId = 4`, khoa Chẩn đoán hình ảnh / X-quang lồng ngực (`CCHN-0004`); có lịch #8 (`Confirmed`, tương lai) |
| **Patient** | `bn1@clinic.vn` | Võ Thị Lan | `PatientId = 1`; có lịch #1 (`Completed`) và #6 (`Pending`, tương lai) |
| **Patient** | `bn2@clinic.vn` | Đỗ Văn Hùng | `PatientId = 2`; có lịch #2 (`Completed`, gồm 1 ảnh `Approved` và 1 ảnh `Rejected`) và #7 (`Cancelled`) |
| **Patient** | `bn3@clinic.vn` | Huỳnh Thị Mai | `PatientId = 3`; có lịch #3 (`Confirmed`, bệnh án chưa khóa) và #8 (`Confirmed`, tương lai) |
| **Patient** | `bn4@clinic.vn` | Lâm Quốc Khánh | `PatientId = 4`; có lịch #4 (`Pending`, tương lai) và #9 (`Cancelled`) |
| **Patient** | `bn5@clinic.vn` | Trương Ngọc Yến | `PatientId = 5`; có lịch #5 (`Confirmed`, tương lai) và #10 (`Pending`, tương lai) |

Dữ liệu mẫu khác trong `script.sql`: 3 khoa (`Nội tổng quát`, `Tim mạch`, `Chẩn đoán hình ảnh`), 5 dịch vụ (trong đó dịch vụ #5 `Khám da liễu (tạm ẩn)` có `IsActive = 0`), 3 ảnh mẫu `~/Uploads/mau_xquang_1..3.png`.

---

## 2. Cách cài đặt và chạy bằng IIS Express

1. **Cài lại CSDL từ `Database/script.sql`:**
   - Mở SQL Server Management Studio (SSMS), kết nối vào SQL Server (2016+).
   - Mở file `Database/script.sql` và bấm **Execute (`F5`)**. Script sẽ xóa (nếu đã có) và tạo lại CSDL `ClinicDB` kèm dữ liệu mẫu (có thể chạy lại nhiều lần để reset sạch dữ liệu trước khi test).
2. **Tạo file chuỗi kết nối thật:**
   - Chép `WebsiteYTe/WebsiteYTe/ConnectionStrings.config.example` (hoặc `ConnectionStrings.config.example` ở gốc repo) thành `WebsiteYTe/WebsiteYTe/ConnectionStrings.config` (cùng thư mục với `Web.config`).
   - Sửa `Data Source` thành tên SQL Server trên máy bạn (ví dụ `.\SQLEXPRESS` hoặc `TEN_MAY\SQLEXPRESS`).
3. **Mở và chạy bằng IIS Express:**
   - Mở `WebsiteYTe/WebsiteYTe.slnx` bằng Visual Studio (2019+).
   - Build Solution (`Ctrl+Shift+B`), sau đó bấm **IIS Express (`F5` hoặc `Ctrl+F5`)** để mở ứng dụng trên trình duyệt (bắt đầu từ `Login.aspx` hoặc `Default.aspx`).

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
  2. Nhập họ tên bất kỳ, nhập Email đã tồn tại trong CSDL (ví dụ `bn1@clinic.vn`), nhập mật khẩu và xác nhận mật khẩu hợp lệ (≥ 6 ký tự).
  3. Bấm nút **Đăng ký**.
- **Kết quả mong đợi:** Báo trùng email, không tạo tài khoản mới.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T2 — Đăng nhập sai mật khẩu
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`.
  2. Nhập email hợp lệ (ví dụ `bn1@clinic.vn`) và mật khẩu sai (khác `123456`; chuỗi cụ thể: đặc tả chưa nêu).
  3. Bấm nút **Đăng nhập**.
- **Kết quả mong đợi:** Báo lỗi, không vào được hệ thống.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T3 — Chưa đăng nhập mở thẳng `FrmRecord.aspx`
- **Các bước làm trên giao diện:**
  1. Đảm bảo chưa đăng nhập (hoặc đã đăng xuất).
  2. Gõ trực tiếp URL `FrmRecord.aspx` (hoặc `FrmRecord.aspx?appointmentId=3`) trên thanh địa chỉ trình duyệt.
- **Kết quả mong đợi:** Chuyển về `Login.aspx`.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T4 — Đăng nhập Patient, gõ URL trang Admin
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng tài khoản Patient (ví dụ `bn1@clinic.vn` / `123456`).
  2. Gõ trực tiếp URL trang Admin (ví dụ `FrmAdminUsers.aspx`) trên thanh địa chỉ.
- **Kết quả mong đợi:** Theo bảng mục 11 đặc tả: `Về Login.aspx` *(lưu ý đối chiếu mục 6 và T24 của cùng đặc tả v2.2: đã đăng nhập nhưng sai vai trò chuyển sang `FrmAccessDenied.aspx`)*.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T5 — Đặt lịch giờ quá khứ / sai khung giờ
- **Các bước làm trên giao diện:**
  1. Đăng nhập Patient (`bn1@clinic.vn` / `123456`), vào `FrmDoctorList.aspx` → chọn **Đặt lịch** một bác sĩ (`FrmBookAppointment.aspx?doctorId=1`).
  2. Chọn dịch vụ hoạt động, chọn ngày trong quá khứ (hoặc sửa giá trị ngày/giờ không thuộc khung 30 phút hợp lệ trong tương lai; thao tác cụ thể nếu `ddlTime` không hiện giờ quá khứ: đặc tả chưa nêu).
  3. Bấm **Đặt lịch**.
- **Kết quả mong đợi:** Bị chặn, có thông báo lỗi.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T6 — Hai bệnh nhân đặt cùng bác sĩ, cùng giờ
- **Các bước làm trên giao diện:**
  1. Đăng nhập Patient thứ nhất (ví dụ `bn1@clinic.vn`), mở `FrmBookAppointment.aspx?doctorId=1` ở một tab/trình duyệt; đăng nhập Patient thứ hai (ví dụ `bn2@clinic.vn`) mở cùng bác sĩ, cùng ngày và cùng khung giờ ở tab/trình duyệt khác (hoặc thực hiện tuần tự nếu khung giờ vẫn còn trên form).
  2. Patient thứ nhất bấm **Đặt lịch** thành công; ngay sau đó Patient thứ hai bấm **Đặt lịch** vào đúng khung giờ đó.
- **Kết quả mong đợi:** Người thứ hai bị từ chối (BR-06, BR-21) và có thông báo khung giờ đã có người đặt.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T7 — Doctor khác mở lịch không phải của mình bằng `?id=`
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng tài khoản Doctor không phụ trách lịch (ví dụ `bs2@clinic.vn` / `123456`).
  2. Gõ URL `FrmRecord.aspx?appointmentId=3` (lịch #3 thuộc `bs1@clinic.vn`).
- **Kết quả mong đợi:** Hiển thị thông báo "Không tìm thấy" (không mở được bệnh án của bác sĩ khác).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T8 — Hoàn tất lịch khi còn lượt `PendingReview`
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng `bs1@clinic.vn` / `123456` (có sẵn lịch #3 ở trạng thái `Confirmed`, đã có bệnh án và còn 1 lượt `PendingReview`).
  2. Mở `FrmDoctorAppointments.aspx`, tại dòng lịch #3 bấm **Hoàn tất**.
- **Kết quả mong đợi:** Bị chặn hoàn tất (BR-09), có thông báo còn lượt chẩn đoán đang chờ duyệt.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T9 — Tải file `.exe` hoặc ảnh > 10 MB
- **Các bước làm trên giao diện:**
  1. Đăng nhập Doctor (`bs1@clinic.vn`), mở `FrmRecord.aspx?appointmentId=3`.
  2. Ở khung tải ảnh X-quang, chọn một file `.exe` hoặc một file ảnh dung lượng > 10 MB (tên file cụ thể: đặc tả chưa nêu).
  3. Bấm **Tải ảnh lên**.
- **Kết quả mong đợi:** Bị chặn (BR-14), hiển thị thông báo từ chối, không lưu file và không tạo lượt chẩn đoán.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T10 — Duyệt không nhập kết luận / bác bỏ không nhập lý do
- **Các bước làm trên giao diện:**
  1. Đăng nhập Doctor (`bs1@clinic.vn`), mở `FrmRecord.aspx?appointmentId=3`.
  2. Ở bảng lượt chẩn đoán, bấm **Chọn để duyệt** trên lượt `PendingReview`.
  3. Để trống ô **Kết luận bác sĩ** rồi bấm **Duyệt**; sau đó để trống ô **Lý do bác bỏ** rồi bấm **Bác bỏ**.
- **Kết quả mong đợi:** Validator báo lỗi bắt buộc nhập kết luận khi duyệt / lý do khi bác bỏ, không lưu trạng thái.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T11 — Hủy lịch đã có bệnh án
- **Các bước làm trên giao diện:**
  1. Đăng nhập Doctor (`bs1@clinic.vn`) vào `FrmDoctorAppointments.aspx` (hoặc Patient `bn3@clinic.vn` vào `FrmMyAppointments.aspx`) với lịch #3 (trạng thái `Confirmed` và đã có bệnh án).
  2. Kiểm tra nút **Hủy** trên dòng lịch #3 (hoặc thử gửi thao tác hủy nếu nút còn hiển thị).
- **Kết quả mong đợi:** Bị từ chối hủy (BR-26); nút hủy bị ẩn hoặc máy chủ từ chối với thông báo không thể hủy lịch đã có bệnh án.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T12 — Sau `Completed`: sửa bệnh án
- **Các bước làm trên giao diện:**
  1. Đăng nhập Doctor (ví dụ `bs1@clinic.vn` với lịch #1 `Completed`, hoặc `bs3@clinic.vn` với lịch #2 `Completed`; lịch cụ thể: đặc tả chưa nêu).
  2. Mở `FrmRecord.aspx?appointmentId=1` (hoặc `2`).
- **Kết quả mong đợi:** Trang ở chế độ chỉ đọc (BR-12): ẩn/vô hiệu hóa form sửa bệnh án, upload ảnh và duyệt lượt chẩn đoán.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T13 — Bệnh nhân xem bệnh án có lượt `Rejected` / `PendingReview`
- **Các bước làm trên giao diện:**
  1. Đăng nhập Patient `bn2@clinic.vn` / `123456` (lịch #2 `Completed` có 1 lượt `Approved` và 1 lượt `Rejected` trong `script.sql`; hoặc tự tạo thêm tình huống có `PendingReview` nếu muốn kiểm cả 2).
  2. Mở `FrmMyRecords.aspx`.
- **Kết quả mong đợi:** Chỉ hiển thị lượt `Approved`, không hiển thị lượt `Rejected` hay `PendingReview` (BR-17).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T14 — Admin khóa bệnh nhân đang có lịch tương lai chưa có bệnh án
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@clinic.vn` / `123456`), mở `FrmAdminUsers.aspx`.
  2. Tìm bệnh nhân đang có lịch tương lai (`Pending`/`Confirmed`) chưa có bệnh án (trong `script.sql`: `bn1`, `bn3`, `bn4`, `bn5` đều có lịch tương lai chưa có bệnh án; tài khoản cụ thể: đặc tả chưa nêu).
  3. Bấm **Khóa** tài khoản bệnh nhân đó.
  4. Kiểm tra lại lịch của bệnh nhân (đăng nhập lại sau khi mở khóa hoặc xem bằng tài khoản bác sĩ phụ trách lịch trên `FrmDoctorAppointments.aspx`).
- **Kết quả mong đợi:** Các lịch tương lai chưa có bệnh án tự động chuyển sang `Cancelled` với `CancelledBy = System` (BR-04).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T15 — Admin xóa khoa còn bác sĩ
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@clinic.vn`), mở `FrmAdminDepartments.aspx`.
  2. Bấm **Xóa** ở một khoa đang có bác sĩ (cả 3 khoa trong `script.sql` đều đang có bác sĩ).
- **Kết quả mong đợi:** Bị chặn xóa, có thông báo không thể xóa khoa đang có bác sĩ (BR-27).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T16 — Admin xem thống kê
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@clinic.vn`), mở `FrmAdminStats.aspx`.
- **Kết quả mong đợi:** Hiển thị đúng 4 bảng/chỉ số tổng hợp (lịch theo trạng thái, lịch theo ngày, bác sĩ theo khoa, lượt chẩn đoán theo trạng thái) và không có tên hay thông tin cá nhân bệnh nhân.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T17 — Khách chưa đăng nhập mở `FrmNews`, `FrmServices`, `FrmGioiThieu`
- **Các bước làm trên giao diện:**
  1. Đảm bảo chưa đăng nhập.
  2. Lần lượt mở `FrmNews.aspx`, `FrmServices.aspx`, `FrmGioiThieu.aspx`.
- **Kết quả mong đợi:** Xem được bình thường, không bị đẩy về `Login.aspx` (BR-30).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T18 — Đặt lịch với dịch vụ đã ẩn; Admin xóa dịch vụ đã có lịch
- **Các bước làm trên giao diện:**
  1. Đăng nhập Patient (`bn1@clinic.vn`), mở `FrmBookAppointment.aspx?doctorId=1`, kiểm tra danh sách `ddlService`: dịch vụ #5 `Khám da liễu (tạm ẩn)` (`IsActive = 0`) không xuất hiện.
  2. Đăng nhập Admin (`admin@clinic.vn`), mở `FrmAdminServices.aspx`, bấm **Xóa** một dịch vụ đã có lịch hẹn (ví dụ `Khám tổng quát`).
- **Kết quả mong đợi:** Dịch vụ ẩn không đặt lịch được; xóa dịch vụ đã có lịch bị chặn và gợi ý ẩn thay vì xóa (BR-29).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T19 — Ô đăng nhập nhập `' OR 1=1 --` làm email (SQL Injection)
- **Chuỗi thử nghiệm cần nhập:**
  - Ô Email: `' OR 1=1 --`
  - Ô Mật khẩu: chuỗi bất kỳ (đặc tả chưa nêu, ví dụ `123456`)
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`.
  2. Nhập đúng chuỗi thử nghiệm trên và bấm **Đăng nhập**.
- **Kết quả mong đợi:** Đăng nhập thất bại, không phát sinh lỗi SQL hay ngoại lệ hệ thống (BR-35).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T20 — Admin đăng tin tức có nội dung `<script>alert(1)</script>` (XSS)
- **Chuỗi thử nghiệm cần nhập:**
  - Ô Nội dung (trên `FrmAdminNews.aspx`): `<script>alert(1)</script>` (tiêu đề/tóm tắt: đặc tả chưa nêu, nhập chữ thường hợp lệ)
- **Các bước làm trên giao diện:**
  1. Đăng nhập Admin (`admin@clinic.vn`), mở `FrmAdminNews.aspx`.
  2. Nhập tiêu đề hợp lệ và nhập `<script>alert(1)</script>` vào ô nội dung, bấm **Lưu tin**.
  3. Mở `FrmNews.aspx` và `FrmNewsDetail.aspx?id=...` để xem tin vừa đăng (hoặc ghi nhận nếu `ValidateRequest` chặn ngay lúc gửi biểu mẫu).
- **Kết quả mong đợi:** Hiển thị thành chữ `<script>alert(1)</script>`, không chạy hộp thoại script `alert(1)` (BR-35). *(Ghi chú: nếu `ValidateRequest` mặc định của ASP.NET chặn ngay khi Admin gửi form có `<script>`, ghi nhận hành vi thực tế vào ô Ghi chú).*
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T21 — Đăng nhập sai mật khẩu 5 lần liên tiếp (Khóa tạm 5 phút)
- **Chuỗi thử nghiệm cần nhập:**
  - Ô Email: một tài khoản hợp lệ (ví dụ `bn5@clinic.vn`)
  - Ô Mật khẩu sai (lặp 5 lần): chuỗi bất kỳ khác `123456` (cụ thể: đặc tả chưa nêu, ví dụ `sai123`)
  - Sau đó thử lại với mật khẩu đúng: `123456`
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`.
  2. Nhập email `bn5@clinic.vn` và mật khẩu sai rồi bấm **Đăng nhập**, lặp đủ **5 lần liên tiếp**.
  3. Lần thứ 6 (trong vòng 5 phút), thử đăng nhập lại với mật khẩu đúng `123456`.
  4. Chờ hết 5 phút, đăng nhập lại với `123456`.
- **Kết quả mong đợi:** Bị khóa 5 phút với thông báo rõ (BR-33); trong thời gian khóa không vào được kể cả khi nhập đúng mật khẩu; hết 5 phút đăng nhập lại bình thường.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T22 — Tải file `.exe` đổi tên thành `.png` (Upload giả mạo)
- **Chuỗi / tệp thử nghiệm cần nhập:**
  - Tạo bản sao một file `.exe` bất kỳ (chữ ký đầu `MZ`, tức `4D 5A`) và đổi tên đuôi thành `.png` (tên file cụ thể: đặc tả chưa nêu, ví dụ `gia_mao.png`).
- **Các bước làm trên giao diện:**
  1. Đăng nhập Doctor (`bs1@clinic.vn`), mở `FrmRecord.aspx?appointmentId=3`.
  2. Chọn file `gia_mao.png` vừa tạo ở `FileUpload` và bấm **Tải ảnh lên**.
- **Kết quả mong đợi:** Bị chặn nhờ kiểm tra chữ ký file (`89 50 4E 47` với PNG / `FF D8 FF` với JPG, BR-14), hiển thị thông báo lỗi định dạng.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T23 — Tick "Ghi nhớ email", đóng và mở lại trình duyệt
- **Các bước làm trên giao diện:**
  1. Mở `Login.aspx`, nhập email hợp lệ (ví dụ `bn1@clinic.vn`) và mật khẩu `123456`, tick ô **Ghi nhớ email**, bấm **Đăng nhập**.
  2. Đóng hoàn toàn trình duyệt, mở lại và truy cập `Login.aspx` (hoặc đăng xuất về `Login.aspx`).
- **Kết quả mong đợi:** Ô Email tự điền `bn1@clinic.vn`, ô mật khẩu trống (BR-32).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T24 — Patient đã đăng nhập mở trang của Admin
- **Các bước làm trên giao diện:**
  1. Đăng nhập bằng tài khoản Patient (ví dụ `bn1@clinic.vn` / `123456`).
  2. Mở trực tiếp URL một trang Admin (ví dụ `FrmAdminUsers.aspx` hoặc `FrmAdminStats.aspx`).
- **Kết quả mong đợi:** Chuyển sang trang `FrmAccessDenied.aspx` (BR-18).
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

### T25 — Mở site đã triển khai trên IIS, đăng nhập, tải ảnh X-quang
- **Các bước làm trên giao diện:**
  1. Triển khai site lên IIS (theo mục 15.2 đặc tả; cấp quyền ghi cho `IIS_IUSRS` trên thư mục `Uploads`).
  2. Mở site đã triển khai trên IIS, đăng nhập bằng tài khoản Doctor (tài khoản cụ thể: đặc tả chưa nêu, ví dụ `bs1@clinic.vn` / `123456`).
  3. Mở `FrmRecord.aspx?appointmentId=3` và tải lên một ảnh X-quang `.jpg`/`.png` hợp lệ (≤ 10 MB).
- **Kết quả mong đợi:** Site chạy bình thường, ảnh lưu được vào thư mục `Uploads/xray/` và hiển thị xem trước.
- **Đạt / Lỗi:** `[ ] Đạt  [ ] Lỗi`
- **Ghi chú:** 
- **Tên file ảnh chụp:** 

---

## 4. Bảng tổng hợp kết quả kiểm thử

| Chỉ tiêu | Số lượng |
| --- | --- |
| Tổng số kịch bản | 25 |
| Số kịch bản **Đạt** | ___ / 25 |
| Số kịch bản **Lỗi** | ___ / 25 |

### Danh sách lỗi cần sửa

| STT | Mã kịch bản | Tên trang bị lỗi | Mô tả lỗi thực tế | Ảnh chụp / Ghi chú |
| --- | --- | --- | --- | --- |
| 1 | | | | |
| 2 | | | | |
| 3 | | | | |
