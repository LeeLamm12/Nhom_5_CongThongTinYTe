using System;
using System.Linq;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmMyAppointments : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB(); private int _patientId;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if ((Session["Role"] as string) != Roles.Patient) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            int userId = (int)Session["User"];
            _patientId = _contextDB.Patients.Where(x => x.UserId == userId).Select(x => x.PatientId).FirstOrDefault();
            if (_patientId <= 0) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if (!IsPostBack) { BindStatuses(); ViewState["Status"] = ""; BindAppointments(); }
        }
        // Nạp trạng thái lịch để lọc.
        private void BindStatuses() { ddlStatus.Items.Clear(); ddlStatus.Items.Add(new ListItem("Tất cả trạng thái", "")); ddlStatus.Items.Add(new ListItem("Chờ xác nhận", AppointmentStatus.Pending)); ddlStatus.Items.Add(new ListItem("Đã xác nhận", AppointmentStatus.Confirmed)); ddlStatus.Items.Add(new ListItem("Hoàn tất", AppointmentStatus.Completed)); ddlStatus.Items.Add(new ListItem("Đã hủy", AppointmentStatus.Cancelled)); }
        // Chỉ hiển thị lịch thuộc bệnh nhân đang đăng nhập.
        private void BindAppointments()
        {
            string status = ViewState["Status"] as string ?? ""; var q = _contextDB.Appointments.Where(x => x.PatientId == _patientId);
            if (!string.IsNullOrEmpty(status)) q = q.Where(x => x.Status == status);
            var data = q.OrderByDescending(x => x.ScheduledAt).Select(x => new { x.AppointmentId, x.ScheduledAt, DoctorName = x.Doctors.Users.FullName, DepartmentName = x.Doctors.Departments.Name, ServiceName = x.Services.Name, x.Status, x.Notes, IsCompleted = x.Status == AppointmentStatus.Completed, CanCancel = (x.Status == AppointmentStatus.Pending || x.Status == AppointmentStatus.Confirmed) && !x.MedicalRecords.Any() }).ToList();
            gvAppointments.DataSource = data; gvAppointments.DataBind();
        }
        // Cập nhật bộ lọc và giữ trang phù hợp.
        protected void ddlStatus_SelectedIndexChanged(object sender, EventArgs e) { ViewState["Status"] = ddlStatus.SelectedValue; gvAppointments.PageIndex = 0; BindAppointments(); }
        // Nạp trang lịch kế tiếp.
        protected void gvAppointments_PageIndexChanging(object sender, GridViewPageEventArgs e) { gvAppointments.PageIndex = e.NewPageIndex; BindAppointments(); }
        // Hủy lịch sau khi tải lại theo đúng chủ sở hữu.
        protected void gvAppointments_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "CancelAppointment") return; int id; if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return;
            var a = _contextDB.Appointments.FirstOrDefault(x => x.AppointmentId == id && x.PatientId == _patientId);
            if (a == null) { ShowMessage("Không tìm thấy lịch hẹn.", true); return; }
            if ((a.Status != AppointmentStatus.Pending && a.Status != AppointmentStatus.Confirmed) || _contextDB.MedicalRecords.Any(x => x.AppointmentId == id)) { ShowMessage("Lịch này không thể hủy.", true); return; }
            try { a.Status = AppointmentStatus.Cancelled; a.CancelledBy = CancelledBy.Patient; a.CancelReason = string.IsNullOrWhiteSpace(txtCancelReason.Text) ? null : txtCancelReason.Text.Trim(); _contextDB.SaveChanges(); ShowMessage("Đã hủy lịch hẹn.", false); BindAppointments(); }
            catch (Exception) { ShowMessage("Không thể hủy lịch lúc này. Vui lòng thử lại.", true); }
        }
        // Hiển thị thông báo đã mã hóa.
        private void ShowMessage(string message, bool error) { lblMsg.CssClass = error ? "alert alert-danger d-block" : "alert alert-success d-block"; lblMsg.Text = Server.HtmlEncode(message); }
    }
}

