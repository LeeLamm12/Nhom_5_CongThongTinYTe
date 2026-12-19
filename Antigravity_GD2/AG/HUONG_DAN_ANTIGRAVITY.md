# Hướng dẫn làm Giai đoạn 2 với Antigravity

## A. Cài đặt 1 lần (5 phút)
1. Chép vào **thư mục gốc repo** (nơi có `Database/`, `WebsiteYTe/`, `README.md`):
   - `AGENTS.md` (Antigravity tự nạp ở thư mục gốc workspace; luôn bật, không cần frontmatter)
   - thư mục `docs/` gồm `GD2/` (các phiếu) + `Dacta_NghiepVu_BTL_v2.md` + `QUY_UOC_CODE_ASPX_THEO_CO.md` (bạn tự chép 2 file này vào `docs/`)
2. Mở **đúng thư mục gốc repo** làm workspace (không mở thư mục con: Antigravity chỉ nạp AGENTS.md ở gốc và thư mục cha).
3. Chép `ConnectionStrings.config.example` → `WebsiteYTe/WebsiteYTe/ConnectionStrings.config` (nếu chưa), chạy `Database/script.sql`, mở solution trong **Visual Studio** để build/chạy (Antigravity để viết code, Visual Studio để build và kiểm tra, vì Web Forms cần IIS Express).
4. Chọn chế độ **Planning** (kế hoạch trước, code sau) và chính sách xem xét **Request review** để bạn duyệt kế hoạch. Chọn model mạnh nhất bạn có trong danh sách (ưu tiên model viết code tốt nhất đang bật).

## B. Vòng lặp cho mỗi phiếu (≈ 10–15 bước nhỏ, lặp lại)
1. **Sao lưu**: copy thư mục `WebsiteYTe` thành `backup_truoc_Txx` (ngoài repo).
2. Mở hội thoại/agent mới trong Agent Manager, dán *Prompt mẫu* ở `PROMPTS_Antigravity.md`, đổi tên phiếu.
3. **Đọc kế hoạch** agent trình; kiểm tra nhanh: có đúng file, có phủ đúng BR, không đụng `Models/`, `Web.config`, `script.sql`. Có gì lạ thì nhắn sửa trước khi duyệt.
4. Duyệt → agent code. Xong, agent gửi báo cáo cuối.
5. **Visual Studio**: mở solution, *Build*. Nếu lỗi → dùng *Prompt khi build lỗi*. Lỗi designer: chuột phải `.aspx` → *View Designer*/lưu lại để VS sinh lại designer, hoặc nhờ agent sửa tay.
6. **Chạy thử** theo "Bước test thủ công" trong báo cáo (dữ liệu mẫu: mật khẩu `123456`, tài khoản `bn1@clinic.vn`, `bs1@clinic.vn`, `admin@clinic.vn`).
7. **Gửi tôi review**: nén dự án (bỏ `bin`, `obj`, `.vs`, `packages`) + dán báo cáo cuối của agent. Tôi trả danh sách lỗi → dán vào *Prompt sửa lỗi*.
8. Tôi báo OK → sang phiếu kế.

## C. Mẹo riêng cho Antigravity
- **Tối đa 2 agent chạy song song** trong Agent Manager, và chỉ với phiếu khác file (T01 + T03). Cùng sửa `.csproj` nên 3 agent trở lên dễ ghi đè nhau.
- Hội thoại mới cho **mỗi phiếu** (đỡ lẫn ngữ cảnh). Nếu agent "quên" quy ước, nhắc: "Đọc lại AGENTS.md mục Cạm bẫy Web Forms".
- Đừng để agent tự chạy trình duyệt kiểm thử: Web Forms cần IIS Express/SQL của bạn; test tay nhanh hơn và an toàn hơn.
- Agent hay sai ở 3 điểm của Web Forms: **thiếu `.designer.cs`**, **quên thêm file vào `.csproj`**, **tên navigation property** (`Appointments.Patients`, `Doctors.Users`…). Luôn kiểm tra ba điểm này trước khi gửi tôi.
- Khi xong từng phiếu, chốt bằng một bản sao lưu mới (đừng ghi đè bản cũ), nên nếu hỏng còn quay lại được.
- Thứ tự và mốc: hôm nay (11/12) phải xong luồng chính: T00 → T01/T03 → T02 → T04. Trễ thì bỏ tin tức → ảnh bác sĩ → quản lý dịch vụ.
