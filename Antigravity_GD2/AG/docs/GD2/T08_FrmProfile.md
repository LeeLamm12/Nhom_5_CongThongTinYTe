# T08 – FrmProfile (hồ sơ + đổi mật khẩu)

Đọc `AGENTS.md` (đã tự nạp) + đặc tả mục 5.1 (P-01, P-02), 5.2 (D-01), 8 (BR-02, 18, 35), 12 (bảng Validation). **Mọi vai trò đã đăng nhập** (chưa đăng nhập → Login; không giới hạn vai trò).

## Hồ sơ
- Patient: họ tên, ngày sinh (**RangeValidator** ngày hợp lý: không ở tương lai, không trước 1900), số điện thoại (**RegularExpressionValidator** số VN 10 chữ số bắt đầu 0), địa chỉ, nhóm máu (`ddlBloodType`: A/B/AB/O ± hoặc khớp ràng buộc ở Models). Lưu vào `Users`/`Patients`.
- Doctor/Admin: chỉ xem/sửa họ tên (+ chuyên khoa chỉ đọc). Sau khi đổi họ tên cập nhật `Session["FullName"]`.
- Email chỉ đọc.

## Đổi mật khẩu
Mật khẩu hiện tại (kiểm bằng `Helper.Hash(user.PasswordSalt, input)` với salt hiện có), mật khẩu mới (Required, độ dài tối thiểu 6–8, RegEx tùy), nhập lại (**CompareValidator**). Đổi → **tạo salt mới (Guid)** + hash mới. Không ghi mật khẩu vào log/Cookie/ViewState. Sai mật khẩu hiện tại → thông báo chung.

## Test: Validator client + server (`Page.IsValid`) cho từng ô; đổi mật khẩu xong đăng nhập lại bằng mật khẩu mới được, cũ thì không (T2).
