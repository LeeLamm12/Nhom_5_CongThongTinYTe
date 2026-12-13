using System;
using System.IO;
using System.Linq;
using System.Data.Entity.Infrastructure;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmAdminUsers : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        private const int MaxAvatarBytes = 2 * 1024 * 1024;
        // Chỉ cho quản trị viên truy cập và nạp dữ liệu bảng.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if ((Session["Role"] as string) != Roles.Admin) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if (!IsPostBack) { BindFilters(); BindDepartments(); ViewState["Search"] = ""; ViewState["Role"] = ""; ViewState["Lock"] = ""; ViewState["Sort"] = "FullName"; ViewState["Descending"] = false; }
            BindUsers();
        }
        // Khởi tạo các tùy chọn lọc vai trò và trạng thái khóa.
        private void BindFilters()
        {
            ddlRoleFilter.Items.Add(new ListItem("Tất cả vai trò", "")); ddlRoleFilter.Items.Add(new ListItem("Bệnh nhân", Roles.Patient)); ddlRoleFilter.Items.Add(new ListItem("Bác sĩ", Roles.Doctor)); ddlRoleFilter.Items.Add(new ListItem("Quản trị", Roles.Admin));
            ddlLockFilter.Items.Add(new ListItem("Mọi trạng thái", "")); ddlLockFilter.Items.Add(new ListItem("Đang hoạt động", "false")); ddlLockFilter.Items.Add(new ListItem("Đã khóa", "true"));
        }
        // Nạp danh sách khoa vào biểu mẫu bác sĩ.
        private void BindDepartments()
        {
            ddlDepartment.DataSource = _contextDB.Departments.OrderBy(x => x.Name).Select(x => new { x.DepartmentId, x.Name }).ToList(); ddlDepartment.DataTextField = "Name"; ddlDepartment.DataValueField = "DepartmentId"; ddlDepartment.DataBind();
        }
        // Lọc/sắp xếp trang người dùng theo bộ lọc đã lưu.
        private void BindUsers()
        {
            string search = ViewState["Search"] as string ?? "", role = ViewState["Role"] as string ?? "", locked = ViewState["Lock"] as string ?? "", sort = ViewState["Sort"] as string ?? "FullName"; bool desc = ViewState["Descending"] != null && (bool)ViewState["Descending"];
            var q = _contextDB.Users.AsQueryable(); if (!string.IsNullOrWhiteSpace(search)) q = q.Where(x => x.FullName.Contains(search) || x.Email.Contains(search)); if (role.Length > 0) q = q.Where(x => x.Role == role); if (locked.Length > 0) { bool value = locked == "true"; q = q.Where(x => x.IsLocked == value); }
            if (sort == "Email") q = desc ? q.OrderByDescending(x => x.Email) : q.OrderBy(x => x.Email); else q = desc ? q.OrderByDescending(x => x.FullName) : q.OrderBy(x => x.FullName);
            gvUsers.DataSource = q.Select(x => new { x.UserId, x.FullName, x.Email, x.Role, x.IsLocked, IsDoctor = x.Role == Roles.Doctor }).ToList(); gvUsers.DataBind();
        }
        // Lưu bộ lọc và đưa bảng về trang đầu.
        protected void btnFilter_Click(object sender, EventArgs e) { ViewState["Search"] = txtSearch.Text.Trim(); ViewState["Role"] = ddlRoleFilter.SelectedValue; ViewState["Lock"] = ddlLockFilter.SelectedValue; gvUsers.PageIndex = 0; BindUsers(); }
        // Hiển thị trang bảng được yêu cầu.
        protected void gvUsers_PageIndexChanging(object sender, GridViewPageEventArgs e) { gvUsers.PageIndex = e.NewPageIndex; BindUsers(); }
        // Đổi chiều sắp xếp theo họ tên hoặc email.
        protected void gvUsers_Sorting(object sender, GridViewSortEventArgs e) { ViewState["Descending"] = (ViewState["Sort"] as string) == e.SortExpression && !(bool)ViewState["Descending"]; ViewState["Sort"] = e.SortExpression; BindUsers(); }
        // Chuyển sang sửa bác sĩ, khóa/mở khóa hoặc xóa người dùng.
        protected void gvUsers_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id; if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;
            if (e.CommandName == "EditDoctor") { LoadDoctorForEdit(id); return; }
            if (e.CommandName == "ToggleLock") ToggleLock(id);
            else if (e.CommandName == "DeleteUser") DeleteUser(id);
            BindUsers();
        }
        // Điền dữ liệu bác sĩ được chọn vào biểu mẫu.
        private void LoadDoctorForEdit(int userId)
        {
            var doctor = _contextDB.Doctors.Include("Users").FirstOrDefault(x => x.UserId == userId); if (doctor == null) { ShowMessage("Không tìm thấy hồ sơ bác sĩ.", true); return; }
            hfEditUserId.Value = userId.ToString(); lblFormTitle.Text = "Sửa thông tin bác sĩ"; txtFullName.Text = doctor.Users.FullName; txtEmail.Text = doctor.Users.Email; txtSpecialty.Text = doctor.Specialty; txtLicense.Text = doctor.LicenseNumber; ddlDepartment.SelectedValue = doctor.DepartmentId.ToString(); txtTempPassword.Text = ""; rfvTempPassword.Enabled = false; revTempPassword.Enabled = false;
            if (!string.IsNullOrWhiteSpace(doctor.AvatarPath) && doctor.AvatarPath.StartsWith("~/Uploads/avatars/", StringComparison.OrdinalIgnoreCase) && !doctor.AvatarPath.Contains("..") && !doctor.AvatarPath.Contains("\\")) { imgAvatarPreview.ImageUrl = doctor.AvatarPath; imgAvatarPreview.Visible = true; imgAvatarPreview.Style.Remove("display"); }
            else { imgAvatarPreview.ImageUrl = ""; imgAvatarPreview.Style["display"] = "none"; }
        }
        // Tạo hoặc cập nhật bác sĩ, tài khoản và ảnh đại diện.
        protected void btnSaveDoctor_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            int departmentId, editingId; bool editing = int.TryParse(hfEditUserId.Value, out editingId) && editingId > 0;
            if (!int.TryParse(ddlDepartment.SelectedValue, out departmentId) || !_contextDB.Departments.Any(x => x.DepartmentId == departmentId) || string.IsNullOrWhiteSpace(txtSpecialty.Text) || string.IsNullOrWhiteSpace(txtLicense.Text) || txtFullName.Text.Trim().Length > 100 || txtEmail.Text.Trim().Length > 100 || txtSpecialty.Text.Trim().Length > 100 || txtLicense.Text.Trim().Length > 30) { ShowMessage("Hãy chọn khoa và nhập thông tin hợp lệ cho bác sĩ.", true); return; }
            if (!editing && txtTempPassword.Text.Length < 8) { ShowMessage("Mật khẩu tạm phải có ít nhất 8 ký tự.", true); return; }
            string email = txtEmail.Text.Trim(), license = txtLicense.Text.Trim();
            if (_contextDB.Users.Any(x => x.Email.ToLower() == email.ToLower() && (!editing || x.UserId != editingId))) { ShowMessage("Email đã được sử dụng.", true); return; }
            if (_contextDB.Doctors.Any(x => x.LicenseNumber.ToLower() == license.ToLower() && (!editing || x.UserId != editingId))) { ShowMessage("Số chứng chỉ đã được sử dụng.", true); return; }
            string newAvatar = null, oldAvatar = null; User user = null; Doctors doctor = null;
            try
            {
                if (fuAvatar.HasFile) { if (!TrySaveAvatar(out newAvatar)) return; }
                if (editing) { doctor = _contextDB.Doctors.Include("Users").FirstOrDefault(x => x.UserId == editingId); if (doctor == null) { RemoveNewAvatar(newAvatar); ShowMessage("Không tìm thấy hồ sơ bác sĩ.", true); return; } user = doctor.Users; oldAvatar = doctor.AvatarPath; }
                else { string salt = Guid.NewGuid().ToString(); user = new User { Email = email, FullName = txtFullName.Text.Trim(), Role = Roles.Doctor, PasswordSalt = salt, PasswordHash = Helper.Hash(salt, txtTempPassword.Text), IsLocked = false, FailedLoginCount = 0 }; doctor = new Doctors { Users = user, DepartmentId = departmentId, Specialty = txtSpecialty.Text.Trim(), LicenseNumber = license, AvatarPath = newAvatar }; _contextDB.Doctors.Add(doctor); }
                user.Email = email; user.FullName = txtFullName.Text.Trim(); doctor.DepartmentId = departmentId; doctor.Specialty = txtSpecialty.Text.Trim(); doctor.LicenseNumber = license; if (newAvatar != null) doctor.AvatarPath = newAvatar;
                _contextDB.SaveChanges(); if (newAvatar != null && !string.IsNullOrWhiteSpace(oldAvatar)) DeleteAvatarIfSafe(oldAvatar); ClearForm(); ShowMessage(editing ? "Đã cập nhật bác sĩ." : "Đã tạo tài khoản bác sĩ.", false); BindUsers();
            }
            catch (DbUpdateException) { RemoveNewAvatar(newAvatar); ShowMessage("Email hoặc số chứng chỉ đã tồn tại, hoặc dữ liệu không hợp lệ.", true); }
            catch (Exception) { RemoveNewAvatar(newAvatar); ShowMessage("Không thể lưu thông tin bác sĩ lúc này. Vui lòng thử lại.", true); }
        }
        // Kiểm tra chữ ký ảnh và lưu file bằng tên ngẫu nhiên.
        private bool TrySaveAvatar(out string relative)
        {
            relative = null; string ext = Path.GetExtension(fuAvatar.FileName); bool png = string.Equals(ext, ".png", StringComparison.OrdinalIgnoreCase), jpg = string.Equals(ext, ".jpg", StringComparison.OrdinalIgnoreCase) || string.Equals(ext, ".jpeg", StringComparison.OrdinalIgnoreCase);
            if (!png && !jpg) { ShowMessage("Chỉ chấp nhận ảnh JPG hoặc PNG.", true); return false; }
            string mime = (fuAvatar.PostedFile.ContentType ?? "").ToLowerInvariant(); if ((png && mime != "image/png") || (jpg && mime != "image/jpeg")) { ShowMessage("Định dạng ảnh và loại nội dung không khớp.", true); return false; }
            if (fuAvatar.PostedFile.ContentLength <= 0 || fuAvatar.PostedFile.ContentLength > MaxAvatarBytes) { ShowMessage("Ảnh đại diện tối đa 2 MB.", true); return false; }
            byte[] head = new byte[8]; var stream = fuAvatar.PostedFile.InputStream; stream.Position = 0; int count = stream.Read(head, 0, head.Length); stream.Position = 0;
            bool validPng = count >= 4 && head[0] == 0x89 && head[1] == 0x50 && head[2] == 0x4E && head[3] == 0x47; bool validJpg = count >= 3 && head[0] == 0xFF && head[1] == 0xD8 && head[2] == 0xFF;
            if ((png && !validPng) || (jpg && !validJpg)) { ShowMessage("Nội dung file không phải ảnh đúng định dạng.", true); return false; }
            relative = "~/Uploads/avatars/" + Guid.NewGuid().ToString("N") + (png ? ".png" : ".jpg"); string physical = Server.MapPath(relative);
            try { Directory.CreateDirectory(Path.GetDirectoryName(physical)); fuAvatar.SaveAs(physical); imgAvatarPreview.ImageUrl = relative; imgAvatarPreview.Visible = true; imgAvatarPreview.Style.Remove("display"); return true; }
            catch (Exception) { relative = null; ShowMessage("Không thể lưu ảnh đại diện. Vui lòng thử lại.", true); return false; }
        }
        // Khóa tài khoản và hủy các lịch tương lai đủ điều kiện.
        private void ToggleLock(int userId)
        {
            int currentId = Convert.ToInt32(Session["User"]); if (userId == currentId) { ShowMessage("Bạn không thể khóa tài khoản của chính mình.", true); return; }
            var user = _contextDB.Users.FirstOrDefault(x => x.UserId == userId); if (user == null) { ShowMessage("Không tìm thấy người dùng.", true); return; }
            if (!user.IsLocked && user.Role == Roles.Admin && _contextDB.Users.Count(x => x.Role == Roles.Admin && !x.IsLocked) <= 1) { ShowMessage("Không thể khóa quản trị viên hoạt động cuối cùng.", true); return; }
            try
            {
                user.IsLocked = !user.IsLocked;
                if (user.IsLocked)
                {
                    DateTime now = Helper.Now; var appointments = _contextDB.Appointments.Where(x => x.ScheduledAt > now && (x.Status == AppointmentStatus.Pending || x.Status == AppointmentStatus.Confirmed) && !x.MedicalRecords.Any());
                    if (user.Role == Roles.Doctor) { var ids = _contextDB.Doctors.Where(x => x.UserId == userId).Select(x => x.DoctorId); appointments = appointments.Where(x => ids.Contains(x.DoctorId)); }
                    else if (user.Role == Roles.Patient) { var ids = _contextDB.Patients.Where(x => x.UserId == userId).Select(x => x.PatientId); appointments = appointments.Where(x => ids.Contains(x.PatientId)); }
                    foreach (var a in appointments.ToList()) { a.Status = AppointmentStatus.Cancelled; a.CancelledBy = CancelledBy.System; a.CancelReason = "Tài khoản bị khóa bởi quản trị viên."; }
                }
                _contextDB.SaveChanges(); ShowMessage(user.IsLocked ? "Đã khóa tài khoản và xử lý lịch tương lai đủ điều kiện." : "Đã mở khóa tài khoản.", false);
            }
            catch (Exception) { ShowMessage("Không thể cập nhật trạng thái tài khoản lúc này.", true); }
        }
        // Xóa người dùng chỉ khi không có dữ liệu liên quan.
        private void DeleteUser(int userId)
        {
            int currentId = Convert.ToInt32(Session["User"]); if (userId == currentId) { ShowMessage("Bạn không thể xóa tài khoản của chính mình.", true); return; }
            var user = _contextDB.Users.FirstOrDefault(x => x.UserId == userId); if (user == null) { ShowMessage("Không tìm thấy người dùng.", true); return; }
            if (user.Role == Roles.Admin && _contextDB.Users.Count(x => x.Role == Roles.Admin) <= 1) { ShowMessage("Không thể xóa quản trị viên cuối cùng.", true); return; }
            var doctor = _contextDB.Doctors.FirstOrDefault(x => x.UserId == userId); var patient = _contextDB.Patients.FirstOrDefault(x => x.UserId == userId);
            if ((doctor != null && _contextDB.Appointments.Any(x => x.DoctorId == doctor.DoctorId)) || (patient != null && _contextDB.Appointments.Any(x => x.PatientId == patient.PatientId)) || _contextDB.News.Any(x => x.AuthorUserId == userId)) { ShowMessage("Tài khoản còn dữ liệu liên quan; hãy khóa tài khoản thay vì xóa.", true); return; }
            try { if (doctor != null) _contextDB.Doctors.Remove(doctor); if (patient != null) _contextDB.Patients.Remove(patient); _contextDB.Users.Remove(user); _contextDB.SaveChanges(); ShowMessage("Đã xóa người dùng.", false); }
            catch (Exception) { ShowMessage("Không thể xóa người dùng có dữ liệu liên quan.", true); }
        }
        // Xóa tệp avatar cũ nếu đường dẫn hợp lệ trong thư mục ứng dụng.
        private void DeleteAvatarIfSafe(string path) { try { string physical; if (TryMapAvatar(path, out physical) && File.Exists(physical)) File.Delete(physical); } catch (Exception) { /* Dữ liệu đã lưu; lỗi dọn tệp không được xóa ảnh mới. */ } }
        // Xóa ảnh mới khi giao dịch dữ liệu thất bại.
        private void RemoveNewAvatar(string path) { try { DeleteAvatarIfSafe(path); } catch (Exception) { } }
        // Kiểm tra đường dẫn avatar để chặn thoát thư mục.
        private bool TryMapAvatar(string path, out string physical) { physical = null; if (string.IsNullOrWhiteSpace(path) || !path.StartsWith("~/Uploads/avatars/", StringComparison.OrdinalIgnoreCase)) return false; try { string root = Path.GetFullPath(Server.MapPath("~/Uploads/avatars/")); string file = Path.GetFullPath(Server.MapPath(path)); if (!file.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) return false; physical = file; return true; } catch (Exception) { return false; } }
        // Xóa trạng thái sửa và làm trống biểu mẫu.
        protected void btnClear_Click(object sender, EventArgs e) { ClearForm(); }
        private void ClearForm() { hfEditUserId.Value = "0"; lblFormTitle.Text = "Thêm bác sĩ"; txtFullName.Text = ""; txtEmail.Text = ""; txtTempPassword.Text = ""; txtSpecialty.Text = ""; txtLicense.Text = ""; if (ddlDepartment.Items.Count > 0) ddlDepartment.SelectedIndex = 0; imgAvatarPreview.Visible = true; imgAvatarPreview.ImageUrl = ""; imgAvatarPreview.Style["display"] = "none"; rfvTempPassword.Enabled = true; revTempPassword.Enabled = true; }
        // Hiển thị thông báo đã mã hóa cho quản trị viên.
        private void ShowMessage(string message, bool error) { lblMsg.CssClass = error ? "alert alert-danger d-block" : "alert alert-success d-block"; lblMsg.Text = Server.HtmlEncode(message); }
    }
}
