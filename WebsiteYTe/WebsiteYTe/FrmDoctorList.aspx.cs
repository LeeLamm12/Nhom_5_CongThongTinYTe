using System;
using System.Linq;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmDoctorList : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if ((Session["Role"] as string) != Roles.Patient) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if (!IsPostBack) { BindDepartments(); ViewState["Department"] = ""; ViewState["Search"] = ""; BindDoctors(); }
        }
        // Nạp khoa để người bệnh lọc danh sách.
        private void BindDepartments()
        {
            ddlDepartment.DataSource = _contextDB.Departments.OrderBy(x => x.Name).Select(x => new { x.DepartmentId, x.Name }).ToList();
            ddlDepartment.DataTextField = "Name"; ddlDepartment.DataValueField = "DepartmentId"; ddlDepartment.DataBind(); ddlDepartment.Items.Insert(0, new ListItem("Tất cả khoa", ""));
        }
        // Lọc bác sĩ đang hoạt động, tìm theo tên và giữ trang hiện tại.
        private void BindDoctors()
        {
            string search = ViewState["Search"] as string ?? ""; string department = ViewState["Department"] as string ?? "";
            var query = _contextDB.Doctors.Where(x => !x.Users.IsLocked);
            if (!string.IsNullOrEmpty(search)) query = query.Where(x => x.Users.FullName.Contains(search));
            int departmentId; if (int.TryParse(department, out departmentId)) query = query.Where(x => x.DepartmentId == departmentId);
            var doctors = query.OrderBy(x => x.Users.FullName).Select(x => new { x.DoctorId, FullName = x.Users.FullName, DepartmentName = x.Departments.Name, x.Specialty, x.AvatarPath }).ToList()
                .Select(x => new { x.DoctorId, x.FullName, x.DepartmentName, x.Specialty, AvatarPath = SafeAvatarPath(x.AvatarPath) }).ToList();
            lsvDoctors.DataSource = doctors; lsvDoctors.DataBind();
        }
        // Chỉ hiển thị đường dẫn ảnh nằm trong thư mục avatar của ứng dụng.
        private string SafeAvatarPath(string path)
        {
            if (!string.IsNullOrWhiteSpace(path) && path.StartsWith("~/Uploads/avatars/", StringComparison.OrdinalIgnoreCase) && !path.Contains("..")) return path;
            return "~/Content/doctor-placeholder.svg";
        }
        // Lưu bộ lọc tìm kiếm rồi về trang đầu.
        protected void btnSearch_Click(object sender, EventArgs e) { ViewState["Search"] = txtSearch.Text.Trim(); ViewState["Department"] = ddlDepartment.SelectedValue; dpDoctors.SetPageProperties(0, dpDoctors.PageSize, false); BindDoctors(); }
        // Áp dụng bộ lọc khoa và về trang đầu.
        protected void FilterChanged(object sender, EventArgs e) { ViewState["Department"] = ddlDepartment.SelectedValue; ViewState["Search"] = txtSearch.Text.Trim(); dpDoctors.SetPageProperties(0, dpDoctors.PageSize, false); BindDoctors(); }
        // Nạp lại ListView sau khi DataPager thay đổi trang.
        protected void dpDoctors_PagePropertiesChanging(object sender, PagePropertiesChangingEventArgs e) { dpDoctors.SetPageProperties(e.StartRowIndex, e.MaximumRows, false); BindDoctors(); }
    }
}
