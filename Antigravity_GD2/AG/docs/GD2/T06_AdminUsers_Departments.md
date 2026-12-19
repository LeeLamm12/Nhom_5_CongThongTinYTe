# T06 – FrmAdminUsers + FrmAdminDepartments

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 5.3 (A-01, A-02, A-03), 5.4, 8 (BR-02, 03, 04, 18, 23, 27, 31, 14), 15.1. Vai trò: **Admin**.

## FrmAdminUsers (CRUD đủ Thêm/Sửa/Xóa/Hiển thị – chủ đề 2)
- GridView người dùng: họ tên, email, vai trò, trạng thái khóa; **tìm** tên/email (`Contains`), **lọc** vai trò + khóa/không khóa, sắp xếp theo tên, 10/trang, lọc giữ bằng ViewState (mục 5.4).
- **Thêm bác sĩ** (A-01): form họ tên, email (duy nhất, RegEx), mật khẩu tạm (Required, dài tối thiểu), khoa (`ddlDepartment`), chuyên khoa, số chứng chỉ (duy nhất). Tạo `Users` (Role=Doctor, **salt = `Guid.NewGuid().ToString()`, hash = `Helper.Hash(salt, password)`** (hàm nhận 2 tham số)) + `Doctors` trong **cùng một `SaveChanges`** (transaction ngầm). Bắt trùng email/số chứng chỉ → thông báo.
- **Ảnh đại diện** (BR-31, 14, 34): `FileUpload` jpg/png ≤ **2 MB**, kiểm tra đuôi + ContentType + **chữ ký file** (tái sử dụng cách làm của T03 nếu đã có; nếu chưa, viết hàm dùng chung trong code-behind của trang), lưu `~/Uploads/avatars/` tên Guid, ghi `AvatarPath`, **xem trước**, thay ảnh → xóa file cũ bằng `System.IO.File.Delete`.
- **Sửa** bác sĩ (họ tên, khoa, chuyên khoa, chứng chỉ, ảnh). **Xóa**: chỉ khi chưa có lịch hẹn/dữ liệu liên quan, nếu không → chặn và gợi ý khóa tài khoản. Không cho Admin tự xóa/khóa chính mình, không xóa Admin cuối.
- **Khóa/Mở khóa** (A-02): bật `IsLocked`. Khi **khóa**: tự **hủy** các lịch Pending/Confirmed **ở tương lai và chưa có bệnh án** của người đó (bác sĩ: `DoctorId`; bệnh nhân: `PatientId`), `Status=Cancelled`, `CancelledBy="System"`, `CancelReason` ghi rõ (BR-04). Lịch đã có bệnh án giữ nguyên. Làm trong một `SaveChanges`. (T14)
- Không bao giờ hiển thị `PasswordHash/PasswordSalt`.
- Admin **không** xem nội dung bệnh án.

## FrmAdminDepartments (CRUD, BR-27)
- GridView khoa: Thêm / Sửa (inline hoặc form) / Xóa / Hiển thị, có số bác sĩ mỗi khoa.
- Tên duy nhất (không phân biệt hoa thường, trim); **xóa bị chặn nếu khoa còn bác sĩ** (T15). Xác nhận trước khi xóa.

## Test: T14, T15, tạo bác sĩ rồi đăng nhập được bằng mật khẩu tạm; trùng email báo lỗi; ảnh giả đuôi bị chặn.
