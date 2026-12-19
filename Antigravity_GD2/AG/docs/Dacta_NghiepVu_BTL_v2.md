# Đặc tả nghiệp vụ: Cổng thông tin y tế & hỗ trợ chẩn đoán hình ảnh AI

Bản rút gọn v2.2 (bổ sung dịch vụ, tin tức, ảnh bác sĩ; **tích hợp 10 chủ đề tự học của cô**, xem mục 15) · dành riêng cho **Bài tập lớn môn Lập trình Web ASPX (ASP.NET Web Forms)** · nhóm 3 sinh viên

> **Nguyên tắc của bản này:** làm ít nhưng đủ. Giữ **toàn bộ luồng nghiệp vụ** của đề tài (đặt lịch → khám → bệnh án → AI gợi ý → bác sĩ duyệt → bệnh nhân xem) và **dùng đủ kiến thức cô đã dạy** (Master Page, Validation, UserControl, GridView/ListView, EF, Session…). Bỏ mọi thứ cô không dạy và không cần cho điểm (JWT, Argon2, gRPC, Docker, Clean Architecture, unit test…).

## 0. Thay đổi so với bản v1.1 (17/10/2026)

| Bản v1.1 (.NET 10, API) | Bản v2.0 (ASPX) | Lý do |
| --- | --- | --- |
| .NET 10, Clean Architecture 4 lớp, PostgreSQL | **ASP.NET Web Forms (.NET Framework 4.7/4.8) + SQL Server 2016+** | Đúng yêu cầu cô (Visual Studio 2019+, SQL Server 2016+) |
| EF Core, Guid, Dapper | **Entity Framework 6 – Code First from database**, khóa chính `int IDENTITY` | Đúng quy ước cô; không dùng Dapper |
| JWT + refresh token, Argon2id | **Session** (`Session["User"]`, `Session["Role"]`) + băm **SHA256 có salt** | Cô dạy Session; SHA256 chỉ vài dòng |
| Mã lỗi 403/404/409/503, ProblemDetails | Hiển thị `lblMsg` trên trang, hoặc chuyển về trang đăng nhập | Web Forms không trả mã HTTP kiểu API |
| `IDiagnosisService` + gRPC + Python | **Lớp `MockDiagnosisService`** trả nhãn và độ tin cậy giả | Đủ demo "AI hỗ trợ"; không phải dựng Python |
| Heatmap Grad-CAM | **Bỏ** (không lưu `HeatmapImagePath`) | Chỉ có giá trị khi có AI thật |
| UTC + `TimeProvider` | Dùng `DateTime.Now` (giờ máy chủ) | Một máy, một múi giờ |
| BR-19, BR-24, BR-28, QR check-in | **Bỏ** | Ngoài phạm vi MVP của môn ASPX |
| Docker, GitHub Actions, xUnit, Serilog, OWASP | GitHub Actions, xUnit, Serilog: **bỏ**. **Docker (Dockerfile mức tối thiểu) và OWASP (rút gọn thành checklist bảo mật) được đưa lại** theo 10 chủ đề tự học của cô (mục 15); kiểm thử bằng bảng thủ công (mục 11) | Cô muốn tích hợp chủ đề tự học vào BTL |
| Bảng `MedicalRecords` có `PatientId`, `DoctorId` | Bỏ hai cột này, suy ra qua `Appointment` | Tránh dữ liệu lặp; ít code hơn |
| Tách `Doctors.IsActive` | Dùng `Users.IsLocked` cho cả bác sĩ và bệnh nhân | Một nơi duy nhất cho trạng thái khóa |

**v2.2 (9/12/2026):** tích hợp 10 chủ đề tự học của cô: Cookie ghi nhớ email (BR-32), khóa đăng nhập tạm thời (BR-33), quản lý ảnh có xem trước và xóa (BR-34), bảo mật dữ liệu nhập (BR-35), mật khẩu có salt, trang `FrmAccessDenied`, mục 5.4 tìm kiếm – lọc – phân trang, mục 15 (đối chiếu chủ đề, checklist bảo mật, triển khai IIS / ngrok / hosting / Docker), kiểm thử T19–T25.

**v2.1 (8/12/2026):** thêm bảng `Services` (dịch vụ khám), `News` (tin tức), cột `Doctors.AvatarPath`, `Appointments.ServiceId` và các trang công khai để chiều rộng chức năng ngang báo cáo mẫu (BR-29, BR-30, BR-31).

**Mã BR được giữ nguyên số** (BR-01…BR-27) để khớp với `script.sql` và ghi chú cũ (ví dụ BR-21 là chỉ mục chống trùng lịch). Các BR đã bỏ: BR-19, BR-24, BR-28.

## 1. Mục đích và phạm vi

Cổng thông tin cho một phòng khám: **bệnh nhân đặt lịch**, **bác sĩ quản lý lịch và bệnh án**, và khi buổi khám có ảnh X-quang thì **AI hỗ trợ gợi ý** (nhãn dự đoán + độ tin cậy). AI chỉ là gợi ý; **bác sĩ quyết định cuối cùng**. Toàn bộ dữ liệu demo là dữ liệu giả.

**Trong phạm vi:** đăng ký/đăng nhập/đăng xuất; đặt, xác nhận, hoàn tất, hủy lịch; tạo/sửa bệnh án; tải ảnh, gọi AI giả, duyệt hoặc bác bỏ; bệnh nhân xem bệnh án; Admin quản lý tài khoản, khoa, dịch vụ khám, tin tức, xem thống kê; trang công khai: giới thiệu, liên hệ, dịch vụ, tin tức.

**Ngoài phạm vi:** ca trực, thanh toán (chỉ hiển thị giá dịch vụ, không có luồng thu tiền), email/SMS, đơn thuốc chi tiết từng loại, CT/MRI, huấn luyện AI, heatmap, nhật ký truy cập.

## 2. Ba nguyên tắc nền tảng

1. **Bác sĩ quyết định.** Kết quả AI không tự thành kết luận.
2. **Quyền tối thiểu.** Mỗi vai trò chỉ thấy và làm phần của mình; Admin không đọc nội dung bệnh án.
3. **Một tài khoản, một vai trò** trong ba vai trò: `Patient`, `Doctor`, `Admin`.

## 3. Tác nhân

| Tác nhân | Là ai | Cách có tài khoản |
| --- | --- | --- |
| **Patient** | Người đến khám | Tự đăng ký (`Register.aspx`) |
| **Doctor** | Người khám, tạo bệnh án, duyệt AI | Do Admin tạo |
| **Admin** | Quản trị hệ thống | Có sẵn trong `script.sql` |
| **Hệ thống** | Tự hủy lịch khi khóa tài khoản (BR-04) | Không có tài khoản |

## 4. Quy trình khám từ đầu đến cuối (luồng demo chính)

| Bước | Ai | Hành động | Điều kiện trước | Kết quả |
| --- | --- | --- | --- | --- |
| 1 | Patient | Đăng ký, đăng nhập | Email chưa tồn tại | Có tài khoản + hồ sơ Patient |
| 2 | Patient | Chọn bác sĩ, ngày, khung giờ → Đặt lịch | Bác sĩ không bị khóa; giờ ở tương lai, đúng khung 30 phút; không trùng (BR-05, 06, 21) | Lịch **Pending** |
| 3 | Doctor | Xác nhận lịch | Là bác sĩ của lịch; lịch Pending | **Confirmed** |
| 4 | Doctor | Tạo bệnh án | Lịch Confirmed; chưa có bệnh án (BR-11, BR-22) | Có bệnh án |
| 5 | Doctor | Chọn ảnh X-quang → hệ thống kiểm tra → tải lên → **xem trước**, rồi bấm "Phân tích AI" (BR-14, BR-34) | Lịch Confirmed, bệnh án chưa khóa; jpg/png ≤ 10 MB (BR-14, BR-25) | Có lượt chẩn đoán **PendingReview** |
| 6 | Doctor | Nhập kết luận → **Duyệt**, hoặc nhập lý do → **Bác bỏ** | Lượt PendingReview | **Approved** / **Rejected** |
| 7 | Doctor | Hoàn tất lịch | Đã có bệnh án; không còn lượt PendingReview (BR-09) | **Completed**; bệnh án bị khóa (BR-12) |
| 8 | Patient | Xem bệnh án của mình | Lịch Completed | Thấy ghi chú, đơn thuốc, kết quả **Approved** (BR-17) |

Nếu bước 5 gặp lỗi (ví dụ lưu file thất bại): `try/catch`, hiện `lblMsg`, **không tạo** lượt chẩn đoán.

## 5. Chức năng theo vai trò

### 5.1 Bệnh nhân

| Mã | Chức năng | Trang |
| --- | --- | --- |
| P-01 | Đăng ký, đăng nhập (có "Ghi nhớ email" bằng Cookie, BR-32), đăng xuất, đổi mật khẩu | `Register`, `Login`, `FrmProfile` |
| P-02 | Xem/sửa hồ sơ (ngày sinh, địa chỉ, nhóm máu) | `FrmProfile` |
| P-03 | Xem danh sách bác sĩ (lọc theo khoa, **tìm theo tên**) | `FrmDoctorList` |
| P-04 | Đặt lịch hẹn (chọn dịch vụ, bác sĩ, ngày, khung giờ) | `FrmBookAppointment` |
| P-05 | Xem lịch của mình, hủy lịch | `FrmMyAppointments` |
| P-06 | Xem bệnh án và kết quả đã duyệt (chỉ đọc) | `FrmMyRecords` |
| P-07 | Xem dịch vụ, tin tức, giới thiệu, liên hệ (cả khách chưa đăng nhập) | `FrmServices`, `FrmNews`, `FrmNewsDetail`, `FrmGioiThieu`, `FrmLienHe` |

### 5.2 Bác sĩ

| Mã | Chức năng | Trang |
| --- | --- | --- |
| D-01 | Đăng nhập, đổi mật khẩu | `Login`, `FrmProfile` |
| D-02 | Xem lịch của mình (lọc theo ngày, trạng thái) | `FrmDoctorAppointments` |
| D-03 | Xác nhận, hoàn tất, hủy lịch của mình | `FrmDoctorAppointments` |
| D-04 | Tạo/sửa bệnh án cho lịch Confirmed | `FrmRecord` |
| D-05 | Tải ảnh, xem trước, quản lý ảnh (xóa lượt chưa duyệt), gọi AI giả | `FrmRecord` |
| D-06 | Duyệt (kèm kết luận) / bác bỏ (kèm lý do) | `FrmRecord` |
| D-07 | Xem thông tin bệnh nhân và các bệnh án cũ của bệnh nhân đó **với mình** | `FrmRecord` (khung "Bệnh án trước đây") |

### 5.3 Quản trị

| Mã | Chức năng | Trang |
| --- | --- | --- |
| A-01 | Tạo tài khoản bác sĩ (kèm khoa, chuyên khoa, số chứng chỉ, ảnh đại diện) | `FrmAdminUsers` |
| A-02 | Khóa/mở khóa tài khoản bác sĩ, bệnh nhân | `FrmAdminUsers` |
| A-03 | Thêm/sửa/xóa khoa (BR-27) | `FrmAdminDepartments` |
| A-04 | Thống kê đúng **4 chỉ số**: (1) lịch theo trạng thái; (2) lịch theo ngày; (3) bác sĩ theo khoa; (4) lượt chẩn đoán theo trạng thái. Không hiện thông tin cá nhân | `FrmAdminStats` |
| A-05 | Quản lý dịch vụ khám: thêm, sửa, ẩn/hiện, giá (BR-29) | `FrmAdminServices` |
| A-06 | Quản lý tin tức: thêm, sửa, xóa (BR-30) | `FrmAdminNews` |

### 5.4 Tìm kiếm – lọc – phân trang (chủ đề 3 của cô)

Dùng LINQ `Where`, `Contains`, `OrderBy` trên EF; phân trang bằng `GridView` (`AllowPaging`, `PageIndexChanging`) hoặc `DataPager`. Mỗi trang dưới đây phải có đủ các cột "có":

| Trang | Tìm kiếm (`Contains`) | Lọc (`DropDownList`) | Sắp xếp (`OrderBy`) | Phân trang |
| --- | --- | --- | --- | --- |
| `FrmDoctorList` | tên bác sĩ | khoa | tên A–Z | `DataPager`, 6/trang |
| `FrmDoctorAppointments` | tên bệnh nhân | ngày, trạng thái | ngày giờ (bấm tiêu đề cột đổi chiều) | `GridView`, 10/trang |
| `FrmMyAppointments` | – | trạng thái | mới nhất trước | `GridView`, 10/trang |
| `FrmAdminUsers` | tên hoặc email | vai trò, khóa/không khóa | tên | `GridView`, 10/trang |
| `FrmAdminServices` | tên dịch vụ | đang hiện/ẩn | giá | `GridView`, 10/trang |
| `FrmAdminNews` | tiêu đề | – | ngày đăng giảm dần | `GridView`, 10/trang |
| `FrmNews` | tiêu đề | – | mới nhất trước | `DataPager`, 5/trang |

Bộ lọc và chỉ số trang được giữ qua postback bằng `ViewState` (chủ đề 1).

## 6. Ma trận phân quyền

| Chức năng | Patient | Doctor | Admin |
| --- | --- | --- | --- |
| Tự đăng ký | ✅ | ❌ | ❌ |
| Đăng nhập, đổi mật khẩu | ✅ | ✅ | ✅ |
| Đặt lịch | ✅ | ❌ | ❌ |
| Hủy lịch chưa có bệnh án | ✅ lịch của mình | ✅ lịch của mình | ❌ |
| Xác nhận, hoàn tất lịch | ❌ | ✅ lịch của mình | ❌ |
| Tạo/sửa bệnh án, tải ảnh, AI, duyệt/bác bỏ | ❌ | ✅ lịch của mình | ❌ |
| Xem bệnh án | ✅ của mình, sau khi Completed | ✅ của lịch mình phụ trách | ❌ |
| Quản lý tài khoản, khoa, dịch vụ, tin tức, xem thống kê | ❌ | ❌ | ✅ |
| Xem dịch vụ, tin tức, giới thiệu, liên hệ | ✅ | ✅ | ✅ (khách chưa đăng nhập cũng xem được) |

**Cách cài (BR-18), hai lớp, theo mẫu cô dạy:**

1. **Lớp vai trò** – đầu `Page_Load` của mỗi trang:
   ```csharp
   if (Session["User"] == null)                      // chưa đăng nhập
   {
       Response.Redirect("Login.aspx");
       return; // bắt buộc return sau Redirect
   }
   if ((string)Session["Role"] != "Doctor")          // đã đăng nhập nhưng sai vai trò
   {
       Response.Redirect("FrmAccessDenied.aspx");
       return;
   }
   ```
2. **Lớp sở hữu** – khi mở bản ghi theo `QueryString["id"]`, luôn lọc thêm theo người đang đăng nhập, ví dụ
   `ap = _contextDB.Appointments.FirstOrDefault(x => x.AppointmentId == id && x.DoctorId == doctorId);`
   Nếu `null` → hiện "Không tìm thấy" hoặc `Response.Redirect`. **Không** tin mã `id` trên URL.

## 7. Vòng đời trạng thái

Trạng thái lưu **chuỗi** (`nvarchar(20)`) và khai báo bằng lớp hằng, không viết chuỗi rải rác:

```csharp
public static class AppointmentStatus { public const string Pending="Pending", Confirmed="Confirmed", Completed="Completed", Cancelled="Cancelled"; }
public static class ScanStatus        { public const string PendingReview="PendingReview", Approved="Approved", Rejected="Rejected"; }
```

### 7.1 Lịch hẹn

| Từ | Hành động | Sang | Ai |
| --- | --- | --- | --- |
| (mới) | Tạo | Pending | Patient |
| Pending | Xác nhận | Confirmed | Doctor của lịch |
| Confirmed | Hoàn tất | Completed | Doctor của lịch |
| Pending, Confirmed (chưa có bệnh án) | Hủy | Cancelled | Patient hoặc Doctor của lịch |
| Pending, Confirmed (chưa có bệnh án, tương lai) | Hủy tự động khi khóa tài khoản (BR-04) | Cancelled | Hệ thống |
| Confirmed (đã có bệnh án) | Hủy | từ chối (BR-26) | không ai |
| Completed, Cancelled | mọi hành động | không đổi | không ai |

Mỗi lần hủy ghi `CancelReason` và `CancelledBy` (`Patient` / `Doctor` / `System`).

### 7.2 Lượt chẩn đoán ảnh

| Từ | Hành động | Sang |
| --- | --- | --- |
| (mới) | Có kết quả AI | PendingReview |
| PendingReview | Duyệt (bắt buộc có kết luận) | Approved |
| PendingReview | Bác bỏ (bắt buộc có lý do) | Rejected |
| Approved, Rejected | mọi hành động | không đổi |

### 7.3 Tài khoản

`IsLocked = 0` → dùng bình thường. `IsLocked = 1` → không đăng nhập được; bác sĩ bị khóa không còn xuất hiện trong danh sách đặt lịch.

## 8. Quy tắc nghiệp vụ

### Tài khoản
- **BR-01** Mỗi tài khoản đúng một vai trò.
- **BR-02** Email duy nhất. Mật khẩu **băm SHA256 kèm salt riêng từng tài khoản**: `Helper.Hash(salt + password)`; salt là chuỗi Guid lưu ở `Users.PasswordSalt`; không lưu mật khẩu gốc.
- **BR-03** Chỉ bệnh nhân tự đăng ký. Bác sĩ do Admin tạo, kèm khoa, chuyên khoa, số chứng chỉ duy nhất.
- **BR-04** Khi Admin khóa một tài khoản (bác sĩ hoặc bệnh nhân): tự hủy các lịch Pending/Confirmed ở tương lai **chưa có bệnh án** của người đó, ghi `CancelledBy = System`. Lịch đã có bệnh án giữ nguyên.
- **BR-23** Khóa có hiệu lực ngay: `Master.Page_Load` kiểm tra `IsLocked` của người đang đăng nhập ở mỗi lần tải trang; nếu bị khóa thì `Session.Abandon()` và về `Login.aspx`.

### Lịch hẹn
- **BR-05** Chỉ đặt lịch với bác sĩ không bị khóa, vào thời điểm **sau hiện tại**, đúng khung 30 phút (phút 0 hoặc 30). Khung giờ cho chọn: 08:00–11:30 và 13:30–16:30 (sinh bằng code cho `DropDownList`, không cần bảng riêng). Khung giờ **đã có người đặt với bác sĩ đó thì không hiện** trong danh sách (đây là giải thuật "khung giờ trống" dùng trong báo cáo mục 2.4).
- **BR-06** Một bác sĩ không có hai lịch (khác Cancelled) cùng khung giờ; một bệnh nhân cũng vậy.
- **BR-07** Chỉ Pending mới xác nhận được; chỉ Confirmed mới hoàn tất được; chỉ Pending/Confirmed mới hủy được và chỉ khi chưa có bệnh án.
- **BR-08** Chỉ **bác sĩ của lịch** mới xác nhận, hoàn tất, tạo bệnh án, duyệt AI.
- **BR-09** Hoàn tất lịch cần: đã có bệnh án và không còn lượt PendingReview.
- **BR-10** Hủy phải ghi lý do (bắt buộc với bác sĩ, tùy chọn với bệnh nhân).
- **BR-21** Chống trùng khi hai người đặt cùng lúc: ngoài kiểm tra trong code, `script.sql` tạo **chỉ mục duy nhất có điều kiện** trên `(DoctorId, ScheduledAt)` và `(PatientId, ScheduledAt)` với `Status <> 'Cancelled'`. Nếu `SaveChanges()` ném `DbUpdateException` thì báo "Khung giờ vừa có người đặt".
- **BR-22** Không kiểm tra giờ hẹn khi tạo bệnh án, tải ảnh, hoàn tất lịch (để demo ngay, không phải chờ đến giờ hẹn).
- **BR-26** Không hủy được lịch đã có bệnh án.

### Bệnh án
- **BR-11** Mỗi lịch tối đa **một** bệnh án, chỉ tạo khi lịch Confirmed. CSDL ràng buộc duy nhất trên `AppointmentId`.
- **BR-12** Bệnh án sửa được khi lịch chưa Completed. Hoàn tất lịch thì đặt `IsLocked = true` → trang chỉ đọc.
- **BR-13** Bệnh nhân chỉ xem bệnh án của mình và chỉ khi lịch Completed. Bác sĩ chỉ xem bệnh án thuộc lịch mình phụ trách. Admin không xem được bệnh án.

### Ảnh và kết quả AI
- **BR-14** Chỉ nhận jpg/png, tối đa 10 MB. Kiểm tra `FileUpload.HasFile`, đuôi file, `ContentType`, `ContentLength` **và chữ ký file** (PNG bắt đầu `89 50 4E 47`, JPG bắt đầu `FF D8 FF`) để chặn file đổi đuôi. Cần đặt `maxRequestLength="12288"` trong `Web.config`.
- **BR-25** Chỉ tải ảnh khi lịch Confirmed và bệnh án đã tồn tại, chưa khóa.
- **BR-15** Độ tin cậy trong khoảng 0–1; nhãn không rỗng.
- **BR-16** Duyệt bắt buộc có kết luận; bác bỏ bắt buộc có lý do; quyết định đã chốt không đổi lại.
- **BR-17** Bệnh nhân chỉ thấy lượt chẩn đoán **Approved**.

### Danh mục và bảo mật
- **BR-27** Tên khoa duy nhất; chỉ xóa được khoa không còn bác sĩ.
- **BR-29** Dịch vụ khám: tên duy nhất, giá ≥ 0. Chỉ đặt lịch với dịch vụ đang hiển thị (`IsActive = 1`). Dịch vụ đã có lịch hẹn thì **không xóa**, chỉ ẩn.
- **BR-30** Tin tức: chỉ Admin thêm/sửa/xóa; mọi người (kể cả khách chưa đăng nhập) được xem.
- **BR-32** Cookie: ô "Ghi nhớ email" tạo Cookie `RememberEmail` (HttpOnly, hạn 7 ngày) **chỉ chứa email**, tuyệt đối không lưu mật khẩu. Đăng nhập lại thì tự điền email.
- **BR-33** Đăng nhập sai **5 lần liên tiếp** thì khóa đăng nhập **5 phút** (`Users.LockoutUntil`); đăng nhập đúng thì `FailedLoginCount = 0`. Khác với `IsLocked` do Admin khóa.
- **BR-34** Quản lý ảnh: chọn ảnh → kiểm tra (BR-14) → lưu file → **xem trước** (`Image`) → lưu thông tin. Bác sĩ chỉ **xóa được lượt chẩn đoán chưa Approved**: xóa dòng CSDL và xóa file bằng `System.IO.File.Delete(Server.MapPath(...))`. Thay ảnh bác sĩ thì xóa ảnh cũ.
- **BR-35** Bảo mật dữ liệu nhập: truy vấn **chỉ bằng LINQ/EF** (tham số hóa), **cấm nối chuỗi vào câu SQL**; mọi dữ liệu người dùng khi hiển thị đều được mã hóa (`<%: %>`, `Server.HtmlEncode`, `Label.Text`); Validator phía client luôn kèm kiểm tra `Page.IsValid` phía server; `customErrors` bật, không lộ stack trace.
- **BR-31** Ảnh đại diện bác sĩ: jpg/png, tối đa 2 MB, không bắt buộc; lưu `~/Uploads/avatars/` với tên Guid.
- **BR-18** Mọi trang (trừ các trang công khai: `Default`, `Login`, `Register`, `FrmServices`, `FrmNews`, `FrmNewsDetail`, `FrmGioiThieu`, `FrmLienHe`) phải qua kiểm tra Session + sở hữu như mục 6. Chưa đăng nhập → `Login.aspx`; đã đăng nhập nhưng sai vai trò → `FrmAccessDenied.aspx`.
- **BR-20** Ảnh X-quang lưu vào `~/Uploads/xray/`, ảnh bác sĩ vào `~/Uploads/avatars/` (ghi file bằng `Server.MapPath` + `System.IO`), tên file là `Guid`; CSDL chỉ lưu đường dẫn. (Hạn chế: ai có URL đều mở được ảnh; ghi vào mục "Hạn chế" của báo cáo, vì dữ liệu demo là giả.)

## 9. Mô hình dữ liệu (SQL Server, 9 bảng)

Thiết kế CSDL trước bằng `script.sql`, sau đó **Code First from database** để sinh `DbContext` tên `ClinicDB` (thư mục `Models`).

| Bảng | Cột chính | Ràng buộc |
| --- | --- | --- |
| **Users** | UserId (PK), Email, PasswordHash, PasswordSalt, FullName, Role, IsLocked, FailedLoginCount, LockoutUntil | Email UNIQUE; Role thuộc `Patient`/`Doctor`/`Admin` (CHECK) |
| **Departments** | DepartmentId (PK), Name | Name UNIQUE |
| **Doctors** | DoctorId (PK), UserId (FK), DepartmentId (FK), Specialty, LicenseNumber, AvatarPath | LicenseNumber UNIQUE; UserId UNIQUE |
| **Patients** | PatientId (PK), UserId (FK), DateOfBirth, Phone, Address, BloodType | UserId UNIQUE |
| **Appointments** | AppointmentId (PK), PatientId (FK), DoctorId (FK), ServiceId (FK), ScheduledAt, Status, Notes, CancelReason, CancelledBy | CHECK Status; **chỉ mục duy nhất có điều kiện** (BR-21) |
| **MedicalRecords** | RecordId (PK), AppointmentId (FK), DiagnosisNotes, Prescription, CreatedAt, UpdatedAt, IsLocked | AppointmentId UNIQUE (BR-11) |
| **DiagnosticScans** | ScanId (PK), RecordId (FK), ImagePath, AiLabel, Confidence, Status, DoctorConclusion, RejectReason, ScannedAt, ReviewedAt | CHECK Confidence 0–1 (BR-15); CHECK Status; CHECK Approved phải có kết luận, Rejected phải có lý do (BR-16) |
| **Services** | ServiceId (PK), Name, Description, Price, IsActive | Name UNIQUE; CHECK Price ≥ 0 (BR-29) |
| **News** | NewsId (PK), Title, Summary, Content, PostedAt, AuthorUserId (FK) | |

**Quan hệ:** Users 1–0..1 Doctors/Patients · Departments 1–* Doctors · Services 1–* Appointments · Users 1–* News · Patients 1–* Appointments · Doctors 1–* Appointments · Appointments 1–0..1 MedicalRecords · MedicalRecords 1–* DiagnosticScans.

**Dữ liệu mẫu trong `script.sql`:** 1 Admin, 3 khoa, 5 dịch vụ (1 đang ẩn), 4 bác sĩ, 5 bệnh nhân, 10 lịch ở đủ 4 trạng thái, 3 bệnh án, 3 lượt chẩn đoán (Approved, Rejected, PendingReview), 3 tin tức. Mật khẩu demo của mọi tài khoản ghi trong phần hướng dẫn sử dụng của báo cáo.

## 10. Dịch vụ AI giả

Một lớp trong `App_Code`:

```csharp
public interface IDiagnosisService { AiResult Analyze(byte[] image); }

public class MockDiagnosisService : IDiagnosisService
{
    // trả nhãn ngẫu nhiên: "Bình thường", "Nghi viêm phổi", "Nghi tràn dịch màng phổi"
    // độ tin cậy ngẫu nhiên 0.60–0.98
}
public class AiResult { public string Label; public double Confidence; }
```

Có `interface` để trong báo cáo nêu được hướng phát triển: *"thay bằng dịch vụ AI thật mà không sửa trang"*. Không làm gì hơn.

## 11. Bảng kiểm thử thủ công (thay cho unit test)

Mỗi dòng: làm theo bước → kết quả mong đợi. Hân chạy và chụp màn hình; ghi vào phụ lục báo cáo.

| # | Tình huống | Kết quả mong đợi |
| --- | --- | --- |
| T1 | Đăng ký email đã có | Báo trùng email |
| T2 | Đăng nhập sai mật khẩu | Báo lỗi, không vào được |
| T3 | Chưa đăng nhập mở thẳng `FrmRecord.aspx` | Về `Login.aspx` |
| T4 | Đăng nhập Patient, gõ URL trang Admin | Về `Login.aspx` |
| T5 | Đặt lịch giờ quá khứ / sai khung giờ | Bị chặn, có thông báo |
| T6 | Hai bệnh nhân đặt cùng bác sĩ, cùng giờ | Người thứ hai bị từ chối (BR-06, BR-21) |
| T7 | Doctor khác mở lịch không phải của mình bằng `?id=` | "Không tìm thấy" |
| T8 | Hoàn tất lịch khi còn lượt PendingReview | Bị chặn (BR-09) |
| T9 | Tải file `.exe` hoặc ảnh > 10 MB | Bị chặn (BR-14) |
| T10 | Duyệt không nhập kết luận / bác bỏ không nhập lý do | Validator báo lỗi |
| T11 | Hủy lịch đã có bệnh án | Bị từ chối (BR-26) |
| T12 | Sau Completed: sửa bệnh án | Trang chỉ đọc (BR-12) |
| T13 | Bệnh nhân xem bệnh án có lượt Rejected/PendingReview | Không hiện lượt đó (BR-17) |
| T14 | Admin khóa bệnh nhân đang có lịch tương lai chưa có bệnh án | Lịch tự thành Cancelled, `CancelledBy = System` (BR-04) |
| T15 | Admin xóa khoa còn bác sĩ | Bị chặn (BR-27) |
| T16 | Admin xem thống kê | Đúng 4 chỉ số, không có tên bệnh nhân |
| T17 | Khách chưa đăng nhập mở `FrmNews`, `FrmServices`, `FrmGioiThieu` | Xem được bình thường (BR-30) |
| T18 | Đặt lịch với dịch vụ đã ẩn; Admin xóa dịch vụ đã có lịch | Bị chặn (BR-29) |
| T19 | Ô đăng nhập nhập `' OR 1=1 --` làm email | Đăng nhập thất bại, không lỗi SQL (BR-35) |
| T20 | Admin đăng tin tức có nội dung `<script>alert(1)</script>` | Hiển thị thành chữ, không chạy script (BR-35) |
| T21 | Đăng nhập sai mật khẩu 5 lần liên tiếp | Bị khóa 5 phút, thông báo rõ; hết 5 phút đăng nhập lại được (BR-33) |
| T22 | Tải file `.exe` đổi tên thành `.png` | Bị chặn nhờ kiểm tra chữ ký file (BR-14) |
| T23 | Tick "Ghi nhớ email", đóng và mở lại trình duyệt | Email tự điền, mật khẩu thì không (BR-32) |
| T24 | Patient đã đăng nhập mở trang của Admin | Chuyển sang `FrmAccessDenied` |
| T25 | Mở site đã triển khai trên IIS, đăng nhập, tải ảnh X-quang | Chạy bình thường, ảnh lưu được (quyền ghi thư mục `Uploads`) |

## 12. Đối chiếu kiến thức cô đã dạy → nơi dùng trong BTL

Mục này để chắc chắn **không thiếu kỹ thuật nào cô có thể chấm**, và cũng để không làm thừa.

| Nội dung cô dạy | Dùng ở đâu |
| --- | --- |
| Master Page (`ContentPlaceHolder`) | `MPMain.Master`: menu thay đổi theo `Session["Role"]` (3 `Panel`) |
| Web controls, `if (!IsPostBack)` | Mọi trang có `DropDownList`/`GridView` |
| Validation: Required, Compare, Range, RegularExpression, Custom, ValidationSummary | `Register` (Required, RegEx email, Compare nhập lại mật khẩu), `FrmProfile` (Range/RegEx số điện thoại), `FrmBookAppointment` (Custom: giờ tương lai & đúng khung), `FrmRecord` (Required kết luận/lý do) |
| `GridView` + phân trang + `SelectedRow` | `FrmDoctorAppointments`, `FrmMyAppointments`, `FrmAdminUsers`, `FrmAdminDepartments`, `FrmAdminStats` |
| `ListView` + `DataPager` (hoặc `Repeater`) | `FrmDoctorList` (thẻ bác sĩ), `FrmMyRecords`; `Repeater` ở `FrmServices`, `FrmNews` |
| Web User Control `.ascx` | `UCStatusBadge.ascx` (hiện nhãn trạng thái màu) dùng trong 3 trang; hoặc `UCDoctorCard.ascx` |
| `FileUpload` | `FrmRecord` |
| `Session` | Đăng nhập, phân quyền, `Session.Abandon()` khi đăng xuất |
| `QueryString` | `FrmBookAppointment?doctorId=`, `FrmRecord?appointmentId=`, `FrmNewsDetail?id=` |
| `ViewState` | Giữ bộ lọc ngày/trạng thái ở `FrmDoctorAppointments` (một dòng `ViewState["Filter"]`) |
| Entity Framework, LINQ (Where, OrderBy, Join, Add/Remove/SaveChanges) | Toàn bộ truy cập dữ liệu; thống kê dùng `GroupBy` |
| Bootstrap 5 (cô dùng trong `MPUser.Master`) | Nhúng ở Master, dùng `container`, `table`, `btn`, `card` |

**Không dùng:** `SqlDataSource`, `EntityDataSource`, ADO.NET thuần nối chuỗi SQL, jQuery, UpdatePanel. Bảng chủ đề tự học của cô ghi "LINQ to SQL"; nhóm viết **LINQ trên Entity Framework** theo quy ước code của cô (cú pháp `Where`, `Contains`, `OrderBy` giống nhau).

## 13. Cấu trúc project và quy ước đặt tên

```
Nhom_x_CongThongTinYTe/
├─ Models/            ClinicDB.cs + các entity (sinh từ CSDL), ViewModel/
├─ App_Code/          Helper.cs (Hash), Constants.cs (trạng thái), IDiagnosisService.cs, MockDiagnosisService.cs
├─ Uploads/           xray/ (ảnh X-quang), avatars/ (ảnh bác sĩ), mau_* (ảnh mẫu); tên Guid
├─ Deploy/            Dockerfile, IIS_Huong_dan.md, Ngrok_Hosting_Huong_dan.md
├─ UserControls/      UCStatusBadge.ascx
├─ MPMain.Master
├─ Default.aspx  Login.aspx  Register.aspx  FrmProfile.aspx
├─ FrmServices  FrmNews  FrmNewsDetail  FrmGioiThieu  FrmLienHe  Error  FrmAccessDenied  (công khai)
├─ FrmDoctorList  FrmBookAppointment  FrmMyAppointments  FrmMyRecords          (Patient)
├─ FrmDoctorAppointments  FrmRecord                                            (Doctor)
├─ FrmAdminUsers  FrmAdminDepartments  FrmAdminServices  FrmAdminNews  FrmAdminStats  (Admin)
└─ Web.config         connectionStrings, maxRequestLength
```

- Tiền tố control: `txt`, `btn`, `gv`, `ddl`, `lbl`, `lstv`, `rpt`, `chk`, `hpl`.
- Context cấp lớp: `private ClinicDB _contextDB = new ClinicDB();`
- Sau `Response.Redirect(...)` luôn có `return;`.
- Nếu class code-behind trùng tên entity (ví dụ trang `User`) → đổi tên class (`User1`). Đặt tên trang `Frm...` nên ít gặp.
- Mỗi hàm có chú thích tiếng Việt ngắn (cô chấm đọc hiểu code).

## 14. Chuẩn tham chiếu và các điểm tự chốt

Không có phiếu tiêu chí chấm điểm, nên nhóm lấy **báo cáo mẫu `Mau-Baocao_DoAn2.pdf`** làm chuẩn cho cấu trúc và mức độ chi tiết của báo cáo, bổ sung thêm các mục có trong `Mau_BTL_WebForm` (PDM, ràng buộc toàn vẹn, phụ lục hướng dẫn sử dụng và bảng phân công). Chỉ học cách trình bày từ mẫu, nội dung viết lại theo đề tài của nhóm.

Phần phần mềm lấy chuẩn là slide và quy ước code của cô (`QUY_UOC_CODE_ASPX_THEO_CO.md`).

Các điểm nhóm tự chốt (có thể đổi nếu cô yêu cầu khác):

1. **AI mô phỏng** (`MockDiagnosisService`) thay cho AI thật; ghi rõ trong báo cáo ở phần Hạn chế và Hướng phát triển.
2. **Demo cá nhân:** mỗi người trình bày và trả lời về các trang mình đã làm.
3. **Mật khẩu băm SHA256 có salt** (chủ đề Web Security của cô).
4. Bệnh nhân tự đăng ký; Admin không xem bệnh án; khung giờ 30 phút; ảnh ≤ 10 MB; khóa tài khoản tự hủy lịch tương lai; không hủy lịch đã có bệnh án; không kiểm tra giờ hẹn khi khám (để demo).
5. Không làm thanh toán, tin tức, dịch vụ như báo cáo mẫu (ngoài phạm vi đề tài này).
6. Chủ đề tự học 7–10 (IIS, ngrok/hosting, Docker, Git) làm ở **mức tối thiểu đủ chứng minh** (mục 15), không làm sâu.

## 15. Tích hợp 10 chủ đề tự học của cô

Cô muốn các nhóm đưa các chủ đề tự học vào BTL. Bảng dưới cho biết mỗi chủ đề nằm ở đâu và **chứng minh bằng gì** (khi demo hoặc trong báo cáo).

| # | Chủ đề của cô | Tích hợp trong BTL | Bằng chứng |
| --- | --- | --- | --- |
| 1 | Session / Cookie / ViewState | **Session:** đăng nhập, vai trò, đăng xuất `Session.Abandon()`. **Cookie:** ghi nhớ email (BR-32). **ViewState:** giữ bộ lọc và trang ở các lưới (mục 5.4) | Demo T23; báo cáo Chương 1 có bảng so sánh Session – Cookie – ViewState (nơi lưu, thời hạn, dung lượng, bảo mật) |
| 2 | CRUD Web Forms | Đủ **Thêm – Sửa – Xóa – Hiển thị** ở Khoa, Dịch vụ, Tin tức, Người dùng (bác sĩ). `GridView` + LINQ qua EF + SQL Server | Demo bốn thao tác trên `FrmAdminServices` |
| 3 | Search / Filter / Paging | Mục 5.4, bảy trang | Demo ở `FrmDoctorList` và `FrmAdminUsers` |
| 4 | Authentication / Authorization | Login, Logout, 3 vai trò; Admin quản trị, người dùng chỉ dùng chức năng được cấp; `FrmAccessDenied`; kiểm tra sở hữu (BR-18) | T3, T4, T7, T24 |
| 5 | Web Security | Checklist 15.1; mật khẩu có salt, khóa đăng nhập, mã hóa đầu ra, chặn upload giả | T19–T22 và bảng 15.1 trong báo cáo |
| 6 | File Upload | `FrmRecord`: chọn → kiểm tra → upload → **xem trước** → lưu thông tin; quản lý ảnh (xem, xóa) bằng `Server.MapPath` + `System.IO`; ảnh đại diện bác sĩ (BR-14, 31, 34) | T9, T22 |
| 7 | IIS Deployment | Triển khai site lên **IIS** (mục 15.2) | Ảnh chụp IIS Manager + T25 |
| 8 | Git / GitHub | Mỗi người một nhánh, Pull Request vào `main` (file `Huong_dan_GitHub_cho_nhom.docx`) | Ảnh chụp danh sách PR và lịch sử commit đưa vào phụ lục |
| 9 | Triển khai web (hosting free, ngrok) | **ngrok** để mở site cho người khác truy cập; thử **hosting miễn phí** hỗ trợ ASP.NET Framework + SQL Server (mục 15.3) | Link công khai chạy được lúc demo |
| 10 | Docker | `Dockerfile` cho Web Forms (mục 15.4) | Ảnh chụp `docker build`/`docker run`, hoặc `Dockerfile` + mô tả nếu máy không hỗ trợ |

### 15.1 Checklist bảo mật (chủ đề 5), đưa vào báo cáo dạng bảng

| Mối nguy | Cách BTL phòng tránh | Kiểm tra |
| --- | --- | --- |
| SQL Injection | Chỉ truy vấn bằng LINQ/EF (tham số hóa); cấm nối chuỗi SQL (BR-35) | T19 |
| XSS | Mã hóa mọi dữ liệu hiển thị (`<%: %>`, `HtmlEncode`); `ValidateRequest` bật; tin tức lưu văn bản thuần | T20 |
| Lộ mật khẩu | SHA256 + salt riêng (BR-02); không lưu mật khẩu trong Cookie, log hay code | T2 |
| Dò mật khẩu (brute force) | Khóa đăng nhập 5 phút sau 5 lần sai (BR-33) | T21 |
| Dữ liệu nhập sai/độc hại | Validator client + `Page.IsValid` server (BR-35) | T5, T10 |
| Truy cập trái quyền | Kiểm tra vai trò + sở hữu, `FrmAccessDenied` (BR-18) | T3, T4, T7, T24 |
| Upload file độc | Đuôi + `ContentType` + kích thước + chữ ký file + đổi tên Guid (BR-14) | T9, T22 |
| Lộ thông tin lỗi | `customErrors` bật, trang `Error.aspx`; chuỗi kết nối nằm ngoài repo | Cố ý gây lỗi, không thấy stack trace |
| Giả mạo yêu cầu (CSRF) trên ViewState | Giữ nguyên ViewState MAC mặc định (không tắt `enableViewStateMac`) | Ghi trong báo cáo |
| Truyền dữ liệu không mã hóa | Demo chạy HTTP trên máy; qua ngrok hoặc hosting thì có HTTPS. **Hạn chế:** ghi rõ trong báo cáo | |

### 15.2 Triển khai IIS (chủ đề 7)

Viết hướng dẫn `Deploy/IIS_Huong_dan.md` kèm ảnh chụp. Các bước chính: bật IIS và ASP.NET 4.8 trên Windows; **Publish** từ Visual Studio vào thư mục (`C:\inetpub\ClinicWeb`); tạo Site và **Application Pool** (.NET CLR v4.0, Integrated); cấp quyền ghi cho `IIS_IUSRS` trên `Uploads`; đặt chuỗi kết nối bằng **SQL Authentication** (tài khoản `clinic_app` chỉ có quyền trên `ClinicDB`, vì tài khoản Windows của người dùng không chạy được trong App Pool); mở site bằng `http://localhost/` và từ máy khác trong mạng LAN.

### 15.3 ngrok và hosting miễn phí (chủ đề 9)

- **ngrok (bắt buộc làm):** cài ngrok, chạy `ngrok http <cổng-của-site-IIS>` (ví dụ 80) để có đường dẫn HTTPS công khai; ghi lại đường dẫn và cách chạy vào `Deploy/Ngrok_Hosting_Huong_dan.md`. Hạn chế ghi vào báo cáo: máy phải bật, đường dẫn thay đổi theo phiên (tùy gói).
- **Hosting miễn phí (thử):** một số nhà cung cấp miễn phí cho ASP.NET Framework 4.x và SQL Server (ví dụ MonsterASP.NET gói Free, SmarterASP.NET có bản dùng thử 60 ngày không cần thẻ). Điều kiện thay đổi theo thời gian, **kiểm tra lại trên trang của nhà cung cấp trước khi làm**. Cách làm: tạo site + CSDL trên hosting, chạy `script.sql` vào CSDL đó, publish (Web Deploy hoặc FTP), sửa chuỗi kết nối. Nếu mất quá nhiều thời gian thì chỉ làm ngrok và ghi hosting vào hướng phát triển.

### 15.4 Docker (chủ đề 10)

Web Forms chạy trên .NET Framework nên cần **Windows container** (ảnh nền `mcr.microsoft.com/dotnet/framework/aspnet:4.8`), không chạy được bằng Linux container. Mức tối thiểu: `Deploy/Dockerfile` sao chép thư mục publish vào `C:\inetpub\wwwroot`, build và chạy (`docker build`, `docker run -p 8080:80`), chuỗi kết nối trỏ tới SQL Server trên máy chủ (bật TCP/IP, SQL Authentication). Lưu ý: cần Docker Desktop ở chế độ Windows containers, thường yêu cầu Windows Pro/Enterprise/Education; máy Windows Home có thể không chạy được. Khi đó nộp `Dockerfile` + giải thích trong báo cáo và nói rõ lý do. Không làm docker-compose nhiều dịch vụ.
