using System;
using System.Linq;
using System.Data.Entity.Infrastructure;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmAdminDepartments : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        // Chỉ quản trị viên được thao tác danh mục khoa.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if ((Session["Role"] as string) != Roles.Admin) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            BindDepartments();
        }
        // Nạp danh sách khoa kèm số lượng bác sĩ.
        private void BindDepartments()
        {
            gvDepartments.DataSource = _contextDB.Departments.OrderBy(x => x.Name).Select(x => new { x.DepartmentId, x.Name, DoctorCount = x.Doctors.Count() }).ToList(); gvDepartments.DataBind();
        }
        // Chọn một khoa để sửa hoặc xóa khi không còn bác sĩ.
        protected void gvDepartments_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            int id; if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return; var department = _contextDB.Departments.FirstOrDefault(x => x.DepartmentId == id); if (department == null) { ShowMessage("Không tìm thấy khoa.", true); return; }
            if (e.CommandName == "EditDepartment") { hfDepartmentId.Value = id.ToString(); txtDepartmentName.Text = department.Name; lblFormTitle.Text = "Sửa khoa"; return; }
            if (e.CommandName == "DeleteDepartment")
            {
                if (_contextDB.Doctors.Any(x => x.DepartmentId == id)) { ShowMessage("Không thể xóa khoa đang có bác sĩ.", true); return; }
                try { _contextDB.Departments.Remove(department); _contextDB.SaveChanges(); ClearForm(); ShowMessage("Đã xóa khoa.", false); BindDepartments(); }
                catch (Exception) { ShowMessage("Không thể xóa khoa lúc này. Vui lòng thử lại.", true); }
            }
        }
        // Tạo mới hoặc đổi tên khoa sau khi kiểm tra trùng không phân biệt hoa thường.
        protected void btnSaveDepartment_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return; string name = txtDepartmentName.Text.Trim(); if (name.Length == 0) return; int id; bool editing = int.TryParse(hfDepartmentId.Value, out id) && id > 0;
            if (_contextDB.Departments.Any(x => x.Name.ToLower() == name.ToLower() && (!editing || x.DepartmentId != id))) { ShowMessage("Tên khoa đã tồn tại.", true); return; }
            try { var department = editing ? _contextDB.Departments.FirstOrDefault(x => x.DepartmentId == id) : new Departments(); if (department == null) { ShowMessage("Không tìm thấy khoa.", true); return; } department.Name = name; if (!editing) _contextDB.Departments.Add(department); _contextDB.SaveChanges(); ClearForm(); BindDepartments(); ShowMessage(editing ? "Đã cập nhật khoa." : "Đã thêm khoa.", false); }
            catch (DbUpdateException) { ShowMessage("Tên khoa đã tồn tại hoặc dữ liệu không hợp lệ.", true); }
            catch (Exception) { ShowMessage("Không thể lưu khoa lúc này. Vui lòng thử lại.", true); }
        }
        // Xóa dữ liệu cũ khỏi biểu mẫu.
        protected void btnClearDepartment_Click(object sender, EventArgs e) { ClearForm(); }
        private void ClearForm() { hfDepartmentId.Value = "0"; txtDepartmentName.Text = ""; lblFormTitle.Text = "Thêm khoa"; }
        // Hiển thị thông báo an toàn.
        private void ShowMessage(string message, bool error) { lblMsg.CssClass = error ? "alert alert-danger d-block" : "alert alert-success d-block"; lblMsg.Text = Server.HtmlEncode(message); }
    }
}
