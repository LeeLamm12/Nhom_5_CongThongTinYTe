# T00 – UCStatusBadge.ascx + sửa FrmTemplate (làm ĐẦU TIÊN, nhỏ)

Đọc `AGENTS.md` (đã tự nạp) trước.

## Việc 0: sửa `FrmTemplate.aspx.cs` (trang mẫu GĐ1 thiếu kiểm tra vai trò)
`RequiredRole` đang khai báo nhưng chưa dùng. Thêm sau kiểm tra Session: nếu `(string)Session["Role"] != RequiredRole` → `Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return;`. Lấy `_userId = (int)Session["User"]`. Giữ comment hướng dẫn lớp sở hữu. Các phiếu sau copy từ file đã sửa này.

## Việc 1: UCStatusBadge
Tạo `UserControls/UCStatusBadge.ascx(.cs, .designer.cs)`: nhãn trạng thái màu dùng ở nhiều trang (FrmMyAppointments, FrmDoctorAppointments, FrmRecord).
- Thuộc tính public `string Status { get; set; }`.
- Render một `<span class="badge bg-...">` bằng `Literal`/`Label`, **mã hóa đầu ra**.
- Lịch hẹn: Pending → vàng (`bg-warning text-dark`) "Chờ xác nhận"; Confirmed → xanh dương `bg-primary` "Đã xác nhận"; Completed → xanh lá `bg-success` "Hoàn tất"; Cancelled → xám `bg-secondary` "Đã hủy".
- Lượt chẩn đoán: PendingReview → "Chờ duyệt" (vàng); Approved → "Đã duyệt" (xanh lá); Rejected → "Bị bác bỏ" (đỏ `bg-danger`).
- Giá trị lạ: hiện nguyên văn (đã mã hóa) bằng `bg-light text-dark`.
- Dùng hằng ở `Constants.cs`.
- Cách nhúng (ghi vào báo cáo cuối kèm ví dụ): `<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>` và trong GridView TemplateField: `<uc:StatusBadge runat="server" Status='<%# Eval("Status") %>' />`.
- Tạo một trang thử nhỏ **không commit** hoặc chứng minh nhúng được trong 1 chỗ; không sửa trang của phiếu khác.

## Xong khi
Build được; nhúng được vào GridView; Status truyền vào hiện đúng chữ/màu cả 7 trạng thái.
