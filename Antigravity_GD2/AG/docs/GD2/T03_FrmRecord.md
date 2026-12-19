# T03 – FrmRecord (bệnh án + upload + AI + duyệt)

TRANG KHÓ NHẤT. Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 4 (bước 4–7), 7.2, 8 (BR-08, 11–17, 22, 25, 34, 35), 10, 15.1 (upload độc).
Vai trò: **Doctor**. Mở bằng `?appointmentId=`; lọc `AppointmentId == id && DoctorId == doctorId` (sở hữu), không có → "Không tìm thấy".
**Nên làm 2 đợt, commit riêng:** (A) bệnh án + khung bệnh án trước đây; (B) upload + AI + duyệt/bác bỏ + xóa lượt.

## Đợt A – Bệnh án
- Thông tin bệnh nhân (tên, ngày sinh, nhóm máu…) + ngày giờ hẹn.
- Chỉ **tạo** bệnh án khi lịch **Confirmed** và chưa có (BR-11, BR-22: không kiểm tra giờ hẹn). Một lịch tối đa một bệnh án.
- Form `txtDiagnosisNotes`, `txtPrescription` (Required cho ghi chú chẩn đoán), nút Lưu: tạo/sửa. Gán `CreatedAt`/`UpdatedAt`.
- Bệnh án `IsLocked` hoặc lịch Completed → **trang chỉ đọc** (ẩn/disable nút sửa, upload, duyệt) – BR-12, T12.
- Khung **"Bệnh án trước đây"** (D-07): các bệnh án cũ của **bệnh nhân này với bác sĩ đang đăng nhập** (Repeater/GridView, mã hóa đầu ra).

## Đợt B – Ảnh X-quang (BR-14, 25, 34, 20)
Chỉ cho phép khi lịch Confirmed, bệnh án đã tồn tại và chưa khóa (BR-25).
Luồng: **chọn → kiểm tra → lưu → xem trước → bấm "Phân tích AI"**.
1. `FileUpload fuImage` + nút "Tải ảnh lên".
2. Kiểm tra TẠI SERVER theo thứ tự: `HasFile`; đuôi `.jpg/.jpeg/.png` (so sánh không phân biệt hoa thường); `ContentType` `image/jpeg|image/png`; `ContentLength` ≤ 10 MB; **chữ ký file**: đọc vài byte đầu từ `PostedFile.InputStream` (PNG `89 50 4E 47`, JPG `FF D8 FF`), sau đó **`Position = 0`**. Đuôi/chữ ký không khớp nhau cũng bị chặn (T9, T22).
3. Lưu vào `~/Uploads/xray/` bằng `Server.MapPath`, tên **`Guid` + đuôi chuẩn hóa** (KHÔNG dùng tên người dùng gửi). Tạo thư mục nếu chưa có. Bọc `try/catch`: lỗi → `lblMsg`, **không tạo** lượt chẩn đoán.
4. **Xem trước**: control `Image imgPreview` hiện ảnh vừa lưu (đường dẫn `~/Uploads/xray/...`), lưu đường dẫn tạm trong ViewState; chưa tạo lượt cho đến khi bấm phân tích.
5. "Phân tích AI": gọi `IDiagnosisService.Analyze(bytes)` (đọc byte từ file đã lưu); tạo `DiagnosticScan` Status = `PendingReview`, `AiLabel`, `Confidence` (0–1, BR-15), `ImagePath` (đường dẫn tương đối), `ScannedAt = DateTime.Now`. Đây là chỗ DI: khởi tạo `MockDiagnosisService` một nơi duy nhất.
6. GridView các lượt chẩn đoán của bệnh án: thumbnail, nhãn AI, độ tin cậy (%), UCStatusBadge, kết luận/lý do, ngày.
7. **Duyệt**: bắt buộc `txtConclusion` → Approved + `DoctorConclusion` + `ReviewedAt`. **Bác bỏ**: bắt buộc `txtRejectReason` → Rejected + `RejectReason`. Dùng 2 ValidationGroup riêng (T10). Chỉ lượt PendingReview; quyết định đã chốt không đổi (BR-16). Tải lại lượt theo `ScanId` **và** thuộc bệnh án của lịch này.
8. **Xóa** (chỉ lượt **chưa Approved**, BR-34): xóa dòng CSDL **và** `System.IO.File.Delete(Server.MapPath(ImagePath))` (kiểm tra `File.Exists`; đường dẫn phải nằm trong `Uploads/xray`, chặn path traversal). Có xác nhận (`OnClientClick="return confirm(...)"`).
- Mọi chỗ in tên/ghi chú/kết luận phải mã hóa (BR-35).

## Test (T8–T13 liên quan, T9, T10, T12, T22)
Upload `.exe`, ảnh > 10 MB, `.exe` đổi thành `.png` đều bị chặn; duyệt thiếu kết luận/bác bỏ thiếu lý do báo lỗi; sau Completed trang chỉ đọc; xóa lượt xóa cả file; Doctor khác mở `?appointmentId=` → không tìm thấy.

## Lưu ý với người review
Kiểm tra kỹ: đọc chữ ký file có reset `Position`; tên file không dùng input người dùng; thứ tự kiểm tra; không có `SaveChanges` khi upload lỗi; ownership ở MỌI handler (không chỉ `Page_Load`).
