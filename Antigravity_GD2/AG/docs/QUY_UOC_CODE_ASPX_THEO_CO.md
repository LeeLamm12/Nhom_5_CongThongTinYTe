# QUY ƯỚC VIẾT CODE CÔ DẠY MÔN LẬP TRÌNH WEB ASPX (ASP.NET WEB FORMS)

---

## 1. Công nghệ & phiên bản cô dùng

* **Môi trường phát triển (IDE):** Visual Studio 2019 / Visual Studio 2022 (dành cho Developer) [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 7], Visual Studio 2019 trở lên [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
* **Nền tảng Framework:** .NET Framework 4.7 / .NET Framework 4.6 [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 7].
* **Loại Project:** ASP.NET Web Application (.NET Framework) -> chọn Template **Empty**, tick chọn **Web Forms** [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 9; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 11].
* **Hệ quản trị CSDL:** MS SQL Server (SQL Server 2016 trở lên đối với Bài tập lớn) [Chapter_7_P1_EntityFramework_finish.pdf, Slide 1; YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
* **Cấu hình kết nối CSDL:** Khai báo chuỗi kết nối trong thẻ `<connectionStrings>` của file `Web.config` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5, Slide 12; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12].

---

## 2. Cách truy cập dữ liệu (QUAN TRỌNG NHẤT)

### 2.1. Công nghệ ORM cô sử dụng
* **Entity Framework (LINQ to Entities):** Cô dùng **Entity Framework** làm công nghệ truy cập dữ liệu chính [Chapter_7_P1_EntityFramework_finish.pdf, Slide 3, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1].
* **Mô hình cô dạy chính:** **Code First from database** (hoặc ADO.NET Entity Data Model từ CSDL SQL Server có sẵn) [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 11].
* **Lưu ý đặc biệt:** Tất cả các bài thực hành/demo chính thức đều quy về **Entity Framework (LINQ to Entities)** [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 14].

### 2.2. Cách tạo Model
* **Cách 1 (Thực hành chính trên lớp - Code First from database / ADO.NET Entity Data Model):**
  R-click thư mục `Models` (hoặc project) -> **Add** -> **New Item** -> **ADO.NET Entity Data Model** -> Chọn **Code First from database** -> Kết nối CSDL SQL Server -> Chọn các bảng -> Sinh ra `DbContext` và các lớp Entity tương ứng [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 11].
* **Cách 2 (Code First thuần - Lý thuyết):**
  Tạo thủ công các class Entity với thuộc tính Navigation (`ICollection<T>`, `virtual`), tạo class kế thừa `DbContext` chứa các `DbSet<T>` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 10-12, Slide 13-15].

### 2.3. Tên lớp Context & Khai báo vòng đời Context
* **Tên lớp Context:** Đặt theo tên mô hình/CSDL như `ModelNV`, `QuanLyBanSachEntities`, `ModelQLDangNhap` kế thừa `DbContext` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 11].
* **Khai báo vòng đời Context trong trang WebForm (`.aspx.cs`):**
  * *Cách cô dùng trong các trang Form (Chính thức):* Khai báo một biến context cấp lớp (private field) ở đầu file code-behind:
    ```csharp
    private ModelNV _contextDB = new ModelNV();
    ```
    [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1; Chapter_7_P1_EntityFramework_finish.pdf, Slide 7].
  * *Cách dùng trong khối xử lý ngắn/phân quyền:* Dùng khối `using`:
    ```csharp
    using (ModelQLDangNhap db = new ModelQLDangNhap())
    {
        gvSP.DataSource = db.SanPhams.ToList();
        gvSP.DataBind();
    }
    ```
    [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 11-14; Chapter_7_P2_EntityFramework_LINQ_finish.pdf, Slide 7].

### 2.4. Cách truy vấn & Thao tác dữ liệu (Code mẫu NGUYÊN VĂN)

#### a) Lấy toàn bộ danh sách
```csharp
var lstNV = _contextDB.NhanViens.ToList();
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2]

#### b) Lọc dữ liệu (Where)
```csharp
var lstNVByBP = _contextDB.NhanViens.Where(x => x.MaBP == maBPSelected).ToList();
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 3]

#### c) Sắp xếp (OrderBy / OrderByDescending)
```csharp
gvBoPhan.DataSource = _contextDB.Bophans.OrderBy(x => x.TenBP).ToList();
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2]

#### d) Tìm theo khóa / Lấy dòng đầu tiên (Find / FirstOrDefault)
```csharp
var student = ctx.Students.Where(s => s.StudentName == "Bill").FirstOrDefault<Student>();
```
[Chapter_7_P2_EntityFramework_LINQ_finish.pdf, Slide 7]

#### e) Join nhiều bảng & Chiếu sang ViewModel / Anonymous Type
```csharp
var lstNV = (from nv in _contextDB.NhanViens
             join cv in _contextDB.ChucVus on nv.MaCV equals cv.MaCV
             join bp in _contextDB.Bophans on nv.MaBP equals bp.MaBP
             select new NhanVienViewModel()
             {
                 maNV = nv.MaNV,
                 hoTen = nv.HoNV + " " + nv.TenNV,
                 gioiTinh = nv.Phai,
                 boPhan = bp.TenBP,
                 chucVu = cv.TenCV
             }).OrderBy(x => x.hoTen).ToList();
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 6, Trang 7, Trang 10]

#### f) Thêm dữ liệu (Add + SaveChanges)
```csharp
_contextDB.Bophans.Add(bp);
_contextDB.SaveChanges();
```
[Chapter_7_P2_EntityFramework_LINQ_finish.pdf, Slide 9; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 4]

#### g) Sửa dữ liệu (Update + SaveChanges)
```csharp
_contextDB.Update<Nhanviens>(nv1);
_contextDB.SaveChanges();
```
[Chapter_7_P2_EntityFramework_LINQ_finish.pdf, Slide 9]

#### h) Xóa dữ liệu (Remove + SaveChanges)
```csharp
_contextDB.NhanViens.Remove(nv1);
_contextDB.SaveChanges();
```
[Chapter_7_P2_EntityFramework_LINQ_finish.pdf, Slide 9; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 4]

### 2.5. Danh sách những thứ KHÔNG DÙNG / KHÔNG DẠY
* ❌ **LINQ to SQL (`.dbml`, `DataContext`, `InsertOnSubmit`, `DeleteOnSubmit`, `SubmitChanges`):** Đã bị cô thay thế hoàn toàn bằng **Entity Framework (`DbContext`, `Add`, `Remove`, `SaveChanges`)** [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 14].
* ⚠ **ADO.NET thuần (`SqlConnection`, `SqlCommand`, `SqlDataReader`, `SqlDataAdapter`):** Tài liệu không đề cập trong các bài thực hành chính (chỉ tập trung EF).
* ⚠ **Model First:** Tài liệu không đề cập chi tiết thực hành.

---

## 3. Cấu trúc project & quy ước đặt tên

### 3.1. Cấu trúc thư mục & File trong Project
* **`App_Data`:** Lưu trữ tập tin dữ liệu (`.mdf`, `.xml`...) [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 9].
* **`App_Code`:** Lưu trữ các file source code C# dùng chung (`.cs`) [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 9].
* **`App_Themes`:** Lưu trữ file giao diện (`.skin`, `.css`, hình ảnh) [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 9].
* **`Models` / `ModelView` / `ViewModel`:** Thư mục chứa file `ADO.NET Entity Data Model`, `DbContext`, các lớp Entity và lớp ModelView [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 7].
* **File `.aspx`:** File markup giao diện (chứa Directives, HTML, Server Controls) [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 10].
* **File `.aspx.cs`:** File Code-behind chứa logic xử lý C#, kế thừa từ `System.Web.UI.Page`. Tên class trùng tên trang `.aspx` [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 11].
* **`Web.config`:** File cấu hình kết nối CSDL (`<connectionStrings>`) và thiết lập trang mặc định [Chapter_7_P1_EntityFramework_finish.pdf, Slide 2, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12].

### 3.2. Quy ước đặt tên Control (Tiền tố bắt buộc)

| Loại Control | Tiền tố | Ví dụ cô dùng trong tài liệu | Nguồn tham chiếu |
| :--- | :--- | :--- | :--- |
| **TextBox** | `txt` | `txtTenDN`, `txtMauSo`, `txtNumber`, `txtEmail`, `txtMaBP`, `txtMK`, `txtConfirm` | [Chapter_4_Validation_UserControl.pdf, Slide 3; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2, Trang 4] |
| **Button** | `btn` | `btnCreate`, `btnInsert`, `btnShow`, `btnLogout`, `btnLogin` | [Chapter_3_WebControls.pdf, Slide 4; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4, Trang 11] |
| **GridView** | `gv` / `GridView` | `gvChucVu`, `gvNhanVien`, `gvBoPhan`, `GridViewNv`, `gvSP` | [Chapter_7_P1_EntityFramework_finish.pdf, Slide 7; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2, Trang 12] |
| **DropDownList** | `ddl` / `DropDownList` | `DropDownList1`, `DropDownListChucVu` | [Chapter_3_WebControls.pdf, Slide 4; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2] |
| **Label** | `lbl` | `lblKQ`, `lblSlgNV`, `lblSelectNV`, `lblMsg`, `lblHello` | [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2, Trang 4, Trang 12] |
| **ListBox** | `lst` / `ListBox` | `lstBoPhan`, `ListBox1` | [Chapter_7_P1_EntityFramework_finish.pdf, Slide 6; Chapter_3_WebControls.pdf, Slide 4] |
| **Repeater** | `rpt` / `Repeater` | `RepeaterNV`, `RepeaterBoPhan` | [Chapter_7_P1_EntityFramework_finish.pdf, Slide 8; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 8] |
| **ListView** | `lstv` / `ListView` | `ListViewNV`, `ListViewNhanVien`, `ListViewNvInBP` | [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 6, Trang 8, Trang 10] |
| **CheckBox** | `chk` | `chkNhanVien`, `CheckBox1` | [Chapter_7_P1_EntityFramework_finish.pdf, Slide 8; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 3] |
| **HyperLink** | `hpl` / `HyperLink` | `HyperLink1` | [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 8] |
| **Panel** | `Panel` | `PanelBoPhan` | [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4] |

### 3.3. Quy ước đặt tên Trang / Class
* Tên trang ghép theo cấu trúc dạng `Frm...`: `FrmSC1`, `FrmTestDB`, `FrmUpdate`, `FrmQLNV`, `FrmWithMP`, `FrmValidate` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1-8] hoặc theo chức năng như `Login.aspx`, `Admin.aspx`, `User.aspx`, `NhanVienInBP.aspx` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 9, Trang 11].
* Tên lớp Code-behind trùng tên trang. NẾU trùng tên với lớp Entity (ví dụ trang `User.aspx` trùng tên Entity `User`), cô đổi tên class code-behind thành `User1` để tránh xung đột [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12].

---

## 4. Web Controls & Giao diện

### 4.1. Cú pháp khai báo & Binding dữ liệu các Control chính

#### a) GridView
* Cấu hình markup: `AutoGenerateColumns="false"`, khai báo các `BoundField` (`DataField`, `HeaderText`) và `TemplateField` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 7, Slide 8].
* Phân trang (Paging): `AllowPaging="True"`, `PageSize="10"`, `EnableSortingAndPagingCallback="True"` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 7].
* Code-behind binding:
```csharp
gvChucVu.DataSource = cv;
gvChucVu.DataBind();
```
[Chapter_7_P1_EntityFramework_finish.pdf, Slide 7]
* Lấy giá trị ô từ cột được chọn trên GridView (`SelectedRow`):
```csharp
string maBPSelected = gvBoPhan.SelectedRow.Cells[1].Text;
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 3, Trang 14] *(Lưu ý: Chỉ số Cells[] phụ thuộc vị trí cột Chọn. Nếu cột Chọn ở vị trí 0 thì dữ liệu bắt đầu từ Cells[1] [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 14]).*

#### b) Repeater
* Dùng `<asp:Repeater>` kết hợp `<ItemTemplate>`. Hiển thị dữ liệu bằng `<%# Eval("TenThuocTinh") %>` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 8].
* **Chú ý:** Repeater **không hỗ trợ** phân trang tự động [Chapter_7_P1_EntityFramework_finish.pdf, Slide 8].
```aspx
<asp:Repeater ID="RepeaterNV" runat="server">
    <ItemTemplate>
        <%# Eval("HoTen") %>
    </ItemTemplate>
</asp:Repeater>
```
[Chapter_7_P1_EntityFramework_finish.pdf, Slide 8]

#### c) ListView & DataPager
* Dùng `<asp:ListView>` kết hợp `<ItemTemplate>`.
* Phân trang: Dùng `<asp:DataPager>` với thuộc tính `PagedControlID` trỏ đến ID của ListView, kết hợp `<asp:NextPreviousPagerField>` hoặc `<asp:NumericPagerField>`, bắt sự kiện `OnPreRender` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 9; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 5].

#### d) DropDownList / ListBox
* Cấu hình code-behind:
```csharp
DropDownListChucVu.DataSource = lstV;
DropDownListChucVu.DataValueField = "MaCV";
DropDownListChucVu.DataTextField = "TenCV";
DropDownListChucVu.DataBind();
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2]

#### e) FileUpload
* Thuộc tính: `HasFile`, `FileName`. Phương thức: `SaveAs(...)` [Chapter_3_WebControls.pdf, Slide 1].

### 4.2. Layout, Master Page & Bootstrap
* **Master Page (`MPUser.Master`):** Tệp layout chung cho giao diện [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4].
* **Thư viện UI cô dùng:** **Bootstrap 5**, nhúng file tĩnh trong tệp Master:
```aspx
<link href="Content/bootstrap.min.css" rel="stylesheet" />
<script src="Scripts/bootstrap.bundle.min.js"></script>
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4]
* **Vùng thay đổi nội dung:** Chứa thẻ `<asp:ContentPlaceHolder ID="ContentPlaceHolder1" runat="server">` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4].
* **Trang con (`.aspx`) dùng Master:** Dòng đầu directive khai báo `MasterPageFile="~/MPUser.Master"`, toàn bộ nội dung đặt trong `<asp:Content ContentPlaceHolderID="ContentPlaceHolder1" runat="server">` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 5, Trang 8].

---

## 5. Xử lý sự kiện & Vòng đời trang

### 5.1. Vòng đời trang (Page Life Cycle)
Thứ tự các sự kiện chính xảy ra trên trang ASP.NET Web Forms:
1. `PreInit` -> 2. `Init` -> 3. `InitComplete` -> 4. `PreLoad` -> 5. **`Load` (`Page_Load`)** -> 6. `Control events` -> 7. `LoadComplete` -> 8. `PreRender` -> 9. `UnLoad` [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 10].

### 5.2. Sự kiện `Page_Load` và `IsPostBack`
* `IsPostBack == false`: Trang nạp lần đầu tiên.
* `IsPostBack == true`: Trang được nạp lại do hành động Submit/PostBack từ phía Client [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 10].
* **QUY TẮC BẮT BUỘC:** Việc load dữ liệu lên danh sách (DropDownList, ListBox, GridView không phân trang) PHẢI nằm trong khối `if (!IsPostBack)` để tránh việc nạp lại dữ liệu làm mất giá trị đang chọn của người dùng khi bấm nút [Chapter_7_P1_EntityFramework_finish.pdf, Slide 6; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2].
  * *Ngoại lệ:* Khi dùng GridView có Paging/Phân trang thì không bao trong `if (!IsPostBack)` vì mỗi lần chuyển trang cần load lại dữ liệu [Chapter_7_P1_EntityFramework_finish.pdf, Slide 7].

```csharp
protected void Page_Load(object sender, EventArgs e)
{
    if (!IsPostBack)
    {
        var lstV = _contextDB.ChucVus.ToList();
        DropDownListChucVu.DataSource = lstV;
        DropDownListChucVu.DataValueField = "MaCV";
        DropDownListChucVu.DataTextField = "TenCV";
        DropDownListChucVu.DataBind();
    }
}
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2]

### 5.3. Quản lý trạng thái (State Management)
* **ViewState:** Quản lý trạng thái ở Client (tự động tạo thẻ hidden `__VIEWSTATE`). Gán/Lấy thủ công: `ViewState["Key"] = value;` [Chapter_3_WebControls.pdf, Slide 2, Slide 3].
* **Session:** Lưu thông tin phiên làm việc phía Server (thông tin đăng nhập, vai trò, giỏ hàng) [Chapter_3_WebControls.pdf, Slide 3; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 11].
  * Gán Session: `Session["User"] = nd.Username; Session["Role"] = nd.Role;` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12]
  * Xóa Session (Đăng xuất): `Session.Abandon(); Response.Redirect("Login.aspx");` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 13]
* **QueryString:** Truyền tham số trên URL qua `Request.QueryString["tên_biến"]` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 7, Trang 9].
```csharp
string maBP = Request.QueryString["id"];
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 9]

---

## 6. Validation & UserControl

### 6.1. Validation Controls (Các thuộc tính cô dùng)

| Control | Mục đích sử dụng | Thuộc tính quan trọng | Code mẫu / Thiết lập nguyên văn | Nguồn tham chiếu |
| :--- | :--- | :--- | :--- | :--- |
| **RequiredFieldValidator** | Kiểm tra rỗng / khác giá trị ban đầu | `ControlToValidate`, `ErrorMessage`, `InitialValue`, `Text` | `<asp:RequiredFieldValidator ID="RequiredFieldValidator1" runat="server" ErrorMessage="RequiredFieldValidator" ControlToValidate="txtMauSo" InitialValue="0">Mẫu số phải khác 0</asp:RequiredFieldValidator>` | [Chapter_4_Validation_UserControl.pdf, Slide 2, Slide 3] |
| **CompareValidator** | So sánh 2 control hoặc kiểm tra kiểu dữ liệu | `ControlToValidate`, `ControlToCompare`, `Operator`, `Type`, `ValueToCompare` | `<asp:CompareValidator ID="CompareValidator2" runat="server" ControlToValidate="txtKhoa" ErrorMessage="Khóa học phải lớn hơn 20" Operator="GreaterThanEqual" Type="Integer" ValueToCompare="20"></asp:CompareValidator>` | [Chapter_4_Validation_UserControl.pdf, Slide 3; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1] |
| **RangeValidator** | Kiểm tra nằm trong khoảng | `ControlToValidate`, `MinimumValue`, `MaximumValue`, `Type` | `MinimumValue="1"`, `MaximumValue="20"`, `Type="Integer"` | [Chapter_4_Validation_UserControl.pdf, Slide 4] |
| **RegularExpressionValidator** | Kiểm tra theo mẫu Biểu thức chính quy | `ControlToValidate`, `ValidationExpression`, `ErrorMessage` | `<asp:RegularExpressionValidator ID="RegularExpressionValidator2" runat="server" ControlToValidate="txtMSSV" ErrorMessage="phải đủ 7 ký tự" ValidationExpression="^[a-zA-Z0-9]{7}$"></asp:RegularExpressionValidator>` | [Chapter_4_Validation_UserControl.pdf, Slide 4, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1] |
| **CustomValidator** | Tự kiểm tra logic trên Server/Client | `ServerValidate` (event), `ClientValidationFunction` | *Xem đoạn code bên dưới* | [Chapter_4_Validation_UserControl.pdf, Slide 6] |
| **ValidationSummary** | Gom tất cả thông báo lỗi hiển thị | `HeaderText`, `ShowMessageBox`, `ShowSummary` | `<asp:ValidationSummary ID="ValidationSummary1" runat="server" HeaderText="Một số lỗi trên form:" ShowMessageBox="True" />` | [Chapter_4_Validation_UserControl.pdf, Slide 2, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1] |

* **Code mẫu nguyên văn CustomValidator (`ServerValidate`):**
```csharp
protected void CustomValidator1_ServerValidate(object source, ServerValidateEventArgs args)
{
    args.IsValid = false;
    if (txtCheck.Text == "abc")
        args.IsValid = true;
}
```
[Chapter_4_Validation_UserControl.pdf, Slide 6]

* **Thiết lập ValidationGroup:**
```aspx
<asp:TextBox ID="txtValidateGroup" runat="server"></asp:TextBox>
<asp:RequiredFieldValidator ID="RequiredFieldValidator2" runat="server" ErrorMessage="RequiredFieldValidator" ControlToValidate="txtValidateGroup" ValidationGroup="valGroup1"></asp:RequiredFieldValidator>
<asp:Button ID="Button1" runat="server" Text="Button" ValidationGroup="valGroup1" />
```
[Chapter_4_Validation_UserControl.pdf, Slide 6]

### 6.2. Web User Control (`.ascx`)
* **Định nghĩa:** File chứa giao diện dùng lại `.ascx`, code-behind kế thừa `System.Web.UI.UserControl` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 7, Trang 8].
* **Khai báo & Nhúng vào Master Page / Page:**
```aspx
<%@ Register Src="~/UCBoPhan.ascx" TagPrefix="uc1" TagName="UCBoPhan" %>

<!-- Sử dụng trong HTML Markup -->
<uc1:UCBoPhan runat="server" id="UCBoPhan" />
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 8]

---

## 7. Các chủ đề khác có trong tài liệu

### 7.1. Đăng nhập & Phân quyền trang bằng Session
* **Kiểm tra & Chặn truy cập đầu `Page_Load` (Trang Admin - chỉ Admin được vào):**
```csharp
protected void Page_Load(object sender, EventArgs e)
{
    if (Session["User"] == null || (string)Session["Role"] != "Admin")
    {
        Response.Redirect("Login.aspx");
        return; // Bắt buộc return ngay sau Redirect
    }
    lblHello.Text = "Xin chào Admin: " + Session["User"];
    if (!IsPostBack)
    {
        LoadData();
    }
}
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12, Trang 14]

* **Xử lý nút Đăng nhập (`btnLogin_Click`):**
```csharp
Session["User"] = nd.Username;
Session["Role"] = nd.Role;
if (nd.Role == "Admin")
    Response.Redirect("Admin.aspx");
else
    Response.Redirect("User.aspx");
```
[Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12]

### 7.2. Các chủ đề tự học được phân công cho sinh viên
* ⚠ **Web API:** Tài liệu không đề cập chi tiết code, chỉ liệt kê trong tổng quan framework [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 9].
* **AJAX / File Upload / Security / Responsive:** Sinh viên làm theo các nhóm chủ đề báo cáo [Chu_de_Tuhoc_baocao_k24it_nhom_9_2026.pdf].

---

## 8. Quy ước trong Mẫu báo cáo / Bài tập lớn

### 8.1. Yêu cầu nộp sản phẩm Bài tập lớn (BTL)
* **Công cụ quy định:** HQTCSDL SQL Server 2016 trở lên, Visual Studio 2019 trở lên [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
* **Quy định số lượng:** Mỗi nhóm 3 sinh viên [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
* **Thành phần nộp tệp tin (Thư mục `Nhom_x_TenDT`):**
  1. Source code ứng dụng (file code nhóm nén lại + demo cá nhân) [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
  2. File báo cáo bằng Word [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
  3. Tệp CSDL (`script.sql`) [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
  4. File trình chiếu PowerPoint (`.pptx`) [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].
* **Quyển báo cáo in:** Trình bày theo mẫu, đóng quyển nộp cho Lớp trưởng tập hợp gửi Cô vào ngày báo cáo [YeuCau_BTL_WebForm_gui_lop_dhcntt.docx, Trang 1].

### 8.2. Quy ước trình bày bảng CSDL trong báo cáo
Trong tệp Word báo cáo đồ án/BTL, mỗi bảng CSDL phải được trình bày dưới dạng Bảng có 4 cột bắt buộc: **STT | Tên thuộc tính | Kiểu dữ liệu | Mô tả** (Chỉ rõ Khóa chính, Khóa ngoại, Đã xóa...) [Mau-Baocao_DoAn2.pdf, Trang 2-4].

---

## 9. CHECKLIST CHO AI VIẾT CODE

### Danh sách "NÊN" và "KHÔNG NÊN"

1. **NÊN** tạo Project dưới dạng `ASP.NET Web Application (.NET Framework)` -> Template `Empty` -> Check chọn `Web Forms` [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 9].
2. **NÊN** sử dụng **Entity Framework (LINQ to Entities)** với mô hình **Code First from database** để sinh `DbContext` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1].
3. **NÊN** đặt file tệp ADO.NET Entity Data Model và các file ModelView trong thư mục `Models` hoặc `ModelView` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 5; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 7].
4. **NÊN** khai báo biến Context ở cấp lớp trong file Code-behind: `private ModelNV _contextDB = new ModelNV();` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1].
5. **NÊN** sử dụng phương thức `_contextDB.SaveChanges();` sau khi thực hiện `Add()` hoặc `Remove()` [Chapter_7_P2_EntityFramework_LINQ_finish.pdf, Slide 9].
6. **NÊN** đặt lệnh nạp dữ liệu danh sách trong khối `if (!IsPostBack)` ở hàm `Page_Load` [Chapter_7_P1_EntityFramework_finish.pdf, Slide 6].
7. **NÊN** đặt tiền tố chuẩn cho ID của Control (`txt`, `btn`, `gv`, `ddl`, `lbl`, `lst`, `rpt`, `lstv`, `chk`, `hpl`) [Chapter_4_Validation_UserControl.pdf, Slide 3; Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4].
8. **NÊN** đặt tên trang có tiền tố `Frm...` và tên class Code-behind trùng tên trang (ví dụ `FrmQLNV.aspx` -> class `FrmQLNV`) [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 5].
9. **NÊN** thêm câu lệnh `return;` ngay sau `Response.Redirect(...)` khi kiểm tra phân quyền đầu `Page_Load` [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 14].
10. **NÊN** dùng Bootstrap 5 nhúng trực tiếp trong Master Page (`MPUser.Master`) [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 4].
11. **NÊN** dùng thẻ `<%# Eval("TenField") %>` để hiển thị dữ liệu trong `ItemTemplate` của Repeater và ListView [Chapter_7_P1_EntityFramework_finish.pdf, Slide 8, Slide 9].
12. **KHÔNG NÊN** dùng **LINQ to SQL** (`.dbml`, `DataContext`, `InsertOnSubmit`, `SubmitChanges`) [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 1, Trang 14].
13. **KHÔNG NÊN** dùng các Control kết nối dữ liệu kéo thả visual như `SqlDataSource`, `EntityDataSource`.
14. **KHÔNG NÊN** nạp lại dữ liệu DropDownList ngoài khối `!IsPostBack` khiến bị mất lựa chọn khi PostBack [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 2, Trang 14].
15. **KHÔNG NÊN** quên thuộc tính `runat="server"` trên các Web Control và Form HTML [Chapter_2_GioiThieu_ASP_Net_WebForm.pdf, Slide 12].
16. **KHÔNG NÊN** đặt tên class Code-behind trùng tên Entity mà không đổi tên (phải đổi tên như `User1` nếu trùng Entity `User`) [Hướng dẫn 3 demo thực hành ASP.NET Web Forms (LINQ to Entities).pdf, Trang 12].

---

### PROMPT HỆ THỐNG (Copy đoạn này dán vào AI mới)

```text
Bạn là chuyên gia lập trình ASP.NET Web Forms. Hãy viết code TUÂN THỦ TUYỆT ĐỐI theo quy ước của cô:
1. Chỉ dùng Entity Framework (LINQ to Entities) với DbContext, DbSet, LINQ (Query syntax hoặc Method syntax), Add(), Remove(), SaveChanges(). KHÔNG dùng LINQ to SQL (.dbml, DataContext, SubmitChanges) hay ADO.NET thuần.
2. Khai báo Context cấp lớp: `private ModelNV _contextDB = new ModelNV();`.
3. Đặt tiền tố chuẩn cho Control: txt (TextBox), btn (Button), gv (GridView), ddl (DropDownList), lbl (Label), rpt (Repeater), lstv (ListView), chk (CheckBox).
4. Luôn kiểm tra `if (!IsPostBack)` trong `Page_Load` khi binding dữ liệu danh sách.
5. Kiểm tra phân quyền Session ở đầu `Page_Load` phải có `return;` ngay sau `Response.Redirect()`.
```
