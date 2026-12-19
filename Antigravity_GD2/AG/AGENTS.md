# AGENTS.md – Quy tắc cho mọi agent làm việc trong repo này (luôn được nạp)

## Dự án (đã có code Giai đoạn 1 trong thư mục dự án)
Cổng thông tin y tế: ASP.NET **Web Forms**, .NET Framework 4.8, EF6, SQL Server, Bootstrap 5 (CDN trong Master). Solution `WebsiteYTe`, project `WebsiteYTe/WebsiteYTe/`. Namespace trang: `WebsiteYTe`; hằng/helper: `WebsiteYTe.Code`; entity/DbContext: `WebsiteYTe.Models`.
Đặc tả: `docs/Dacta_NghiepVu_BTL_v2.md`; quy ước của cô: `docs/QUY_UOC_CODE_ASPX_THEO_CO.md` (ĐỌC CẢ HAI trước khi code). Các phiếu việc: `docs/GD2/Txx_*.md`. Mã **BR-xx** nằm trong đặc tả.
**Không dùng Git** cho giai đoạn này: không tạo nhánh, không commit, không push. Làm trực tiếp trong thư mục dự án. Người dùng tự sao lưu thư mục trước mỗi phiếu; agent không xóa/ghi đè file ngoài phạm vi phiếu.

## Những gì ĐÃ CÓ (đọc trước khi code, đừng đoán)
- `Code/Constants.cs`: `Roles` (Patient/Doctor/Admin), `AppointmentStatus`, `ScanStatus`, `CancelledBy`.
- `Code/Helper.cs`: `Helper.Hash(string salt, string password)` (SHA256 hex HOA). `Code/IDiagnosisService.cs` (`AiResult{Label,Confidence}`), `Code/MockDiagnosisService.cs`.
- `MPMain.Master` (ContentPlaceHolder id: **`head`** và **`MainContent`**). Menu theo vai trò đã có link tới mọi trang. `Page_Init` của Master kiểm tra khóa tài khoản.
- Trang trong dự án: `Default`, `Login`, `Register`, `Error`, `FrmAccessDenied`, `FrmTemplate` (đều đã có). Trang mới copy dạng `FrmTemplate`.
- **Session:** `Session["User"]` = **`int` UserId**, `Session["Role"]` = string, `Session["FullName"]` = string. Lấy Patient/Doctor từ UserId: `_contextDB.Patients.FirstOrDefault(p => p.UserId == userId)`, `_contextDB.Doctors.FirstOrDefault(d => d.UserId == userId)`.
- `FrmTemplate.aspx.cs` hiện **chưa** kiểm tra vai trò (xem phiếu T00 sẽ sửa). Mọi trang cần vai trò phải: chưa đăng nhập → `~/Login.aspx`; sai vai trò → `~/FrmAccessDenied.aspx`; mẫu `Response.Redirect(url, false); Context.ApplicationInstance.CompleteRequest(); return;`.

## Tên entity/DbSet/navigation (KHÔNG theo quy tắc số ít/nhiều thông thường!)
DbSet: `Users`(entity `User`), `Patients`(entity **`Patient`**), `Doctors`, `Departments`, `Services`, `News`, `Appointments`, `MedicalRecords`, `DiagnosticScans`.
Navigation: `Doctors.Users`, `Doctors.Departments`; `Patient.User`; `Appointments.Doctors`, `Appointments.Patients`, `Appointments.Services`, `Appointments.MedicalRecords` (ICollection, tối đa 1 phần tử); `MedicalRecords.Appointments`, `MedicalRecords.DiagnosticScans`; `DiagnosticScans.MedicalRecords`; `News.Users`.
Cột chính: Users(UserId, Email, PasswordHash, PasswordSalt, FullName, Role, IsLocked, FailedLoginCount, LockoutUntil); Doctors(DoctorId, UserId, DepartmentId, Specialty, LicenseNumber, AvatarPath); Patient(PatientId, UserId, DateOfBirth?, Phone, Address, BloodType); Appointments(AppointmentId, PatientId, DoctorId, ServiceId, ScheduledAt, Status, Notes, CancelReason, CancelledBy); MedicalRecords(RecordId, AppointmentId, DiagnosisNotes, Prescription, CreatedAt, UpdatedAt?, IsLocked); DiagnosticScans(ScanId, RecordId, ImagePath, AiLabel, Confidence(double), Status, DoctorConclusion, RejectReason, ScannedAt, ReviewedAt?); Services(ServiceId, Name, Description, Price(decimal), IsActive); News(NewsId, Title, Summary, Content, PostedAt, AuthorUserId); Departments(DepartmentId, Name). Độ dài tối đa: xem `[StringLength]` trong `Models/` (validator và `MaxLength` phải khớp).
Dữ liệu mẫu (`Database/script.sql`): mật khẩu mọi tài khoản `123456`; admin@clinic.vn; bs1..bs4@clinic.vn; bn1..bn5@clinic.vn. DB cho bs1 (DoctorId 1) có lịch Confirmed #3 đã có bệnh án chưa khóa + lượt PendingReview (dùng test T03).

## Quy ước BẮT BUỘC (cô chấm theo đây)
- Context cấp lớp `private ClinicDB _contextDB = new ClinicDB();`. Tiền tố control `txt btn gv ddl lbl lstv rpt chk hpl`; trang `Frm...`, tên class = tên trang.
- Truy vấn **chỉ EF/LINQ** (`Where, Contains, OrderBy, Join, Add, Remove, SaveChanges`). CẤM `SqlDataSource`, `EntityDataSource`, ADO.NET/SQL nối chuỗi, LINQ to SQL, UpdatePanel, jQuery.
- Nạp `DropDownList`/`ListBox` trong `if (!IsPostBack)`. **Ngoại lệ của cô:** GridView có phân trang thì nạp lại ở mỗi lần đổi trang/lọc (không bọc cứng trong `!IsPostBack`).
- Kiểm tra **sở hữu** khi mở bản ghi theo QueryString: luôn lọc thêm theo người đăng nhập; không tin `id` trên URL; ở **mọi handler** (nút, lệnh GridView), không chỉ `Page_Load`.
- Hiển thị dữ liệu người dùng luôn mã hóa: `<%: Eval("x") %>`, `Label.Text`, BoundField mặc định encode. Không dùng `<%# Eval %>` cho dữ liệu người dùng (tuân quy ước cô cho dữ liệu cố định; với dữ liệu nhập tay dùng `<%: %>`).
- Validator client luôn kèm `if (!Page.IsValid) return;` server. `UnobtrusiveValidationMode=None` đã bật trong Web.config (không cần jQuery).
- Trạng thái dùng hằng ở `Code/Constants.cs`. Giờ: `DateTime.Now`.
- Mỗi hàm có chú thích tiếng Việt ngắn; giao diện/thông báo tiếng Việt đúng dấu; thông báo qua `lblMsg`/alert Bootstrap. Ghi CSDL/file bọc `try/catch`, không lộ stack trace.
- Giữ bộ lọc/trang bằng `ViewState`.

## Cạm bẫy Web Forms (PHẢI làm)
- Dự án là csproj kiểu cũ: **mỗi file mới phải thêm vào `WebsiteYTe.csproj`**, ví dụ:
  `<Content Include="FrmX.aspx" />` và
  `<Compile Include="FrmX.aspx.cs"><DependentUpon>FrmX.aspx</DependentUpon><SubType>ASPXCodeBehind</SubType></Compile>` và
  `<Compile Include="FrmX.aspx.designer.cs"><DependentUpon>FrmX.aspx</DependentUpon></Compile>`; file `.ascx` tương tự (`<Content Include=...>`, Compile cs + designer). Thư mục `Uploads` thêm `<Folder>`/file mẫu nếu cần. **Sửa csproj bằng chèn dòng (str-replace), không ghi đè cả file** (có thể có phiên khác cùng sửa).
- Mỗi `.aspx` cần `.aspx.designer.cs` khai báo đủ mọi control `runat="server"` (xem `Login.aspx.designer.cs` làm mẫu). Control nằm trong template (GridView/ListView/Repeater) KHÔNG khai báo trong designer.
- Dòng `<%@ Page ... CodeBehind="X.aspx.cs" Inherits="WebsiteYTe.X" MasterPageFile="~/MPMain.Master" %>` đúng mẫu; nội dung đặt trong `<asp:Content ContentPlaceHolderID="MainContent" runat="server">`.
- Thư mục `Uploads/xray`, `Uploads/avatars` có thể chưa tồn tại: `Directory.CreateDirectory` khi ghi.
- `customErrors` đang `RemoteOnly` → trên máy local vẫn thấy lỗi chi tiết là bình thường; không đổi.
- Nếu không build được trong môi trường của agent: nói rõ, và tự rà tên control ↔ designer ↔ code-behind, `using`, namespace.

## Giới hạn phạm vi
**Không sửa** `Models/`, `Web.config`, `Database/script.sql`, `Code/` (trừ khi phiếu cho phép); `MPMain.Master` chỉ T05 được sửa. Cần đổi → dừng việc đó và ghi mục "YÊU CẦU THAY ĐỔI" trong báo cáo. Không làm ngoài phiếu, không refactor file khác.

## Báo cáo cuối (bắt buộc)
1) File tạo/sửa. 2) BR/mã chức năng đã phủ từng cái. 3) Giả định. 4) Bước test thủ công (T# ở mục 11 đặc tả) + kết quả nếu chạy được. 5) YÊU CẦU THAY ĐỔI / tồn đọng.

## Quy trình mỗi phiếu (bắt buộc)
1. Đọc phiếu được giao, `docs/` (đặc tả + quy ước cô), rồi các file nền: `Models/*`, `Code/*`, `MPMain.Master(.cs)`, `FrmTemplate.aspx(.cs)`, `Login.aspx(.cs)`, `Login.aspx.designer.cs`.
2. Lập kế hoạch ngắn (danh sách file sẽ tạo/sửa, BR phủ) rồi mới code. Chỉ làm phạm vi phiếu.
3. Code xong: tự rà checklist: (a) mọi control `runat="server"` ngoài template có trong `.designer.cs`; (b) file mới đã vào `.csproj`; (c) `using`/namespace đúng; (d) mọi handler có kiểm tra vai trò + sở hữu; (e) mọi dữ liệu người dùng được mã hóa; (f) không có SQL nối chuỗi, không SqlDataSource; (g) `DropDownList` nạp trong `!IsPostBack`; (h) mỗi hàm có chú thích tiếng Việt.
4. Thử build nếu môi trường có `msbuild`/`dotnet msbuild` cho .NET Framework (đường dẫn Visual Studio, ví dụ `"C:\Program Files\Microsoft Visual Studio\2022\<Edition>\MSBuild\Current\Bin\MSBuild.exe" WebsiteYTe\WebsiteYTe\WebsiteYTe.csproj /t:Build /v:minimal`). Không build được thì nói rõ, đừng giả vờ đã build.
5. Không cài thêm gói NuGet/npm, không chạy trình cài đặt, không mở trình duyệt đăng nhập tài khoản thật.
