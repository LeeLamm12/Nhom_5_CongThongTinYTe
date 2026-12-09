using System;
using System.Collections.Generic;
using System.Linq;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmMyRecords : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB(); private int _patientId;
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if ((Session["Role"] as string) != Roles.Patient) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            _patientId = _contextDB.Patients.Where(x => x.UserId == (int)Session["User"]).Select(x => x.PatientId).FirstOrDefault();
            if (_patientId <= 0) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if (!IsPostBack) BindRecords();
        }
        // Nạp bệnh án của chính bệnh nhân, chỉ khi lịch đã hoàn tất.
        private void BindRecords()
        {
            int appointmentId; bool filter = int.TryParse(Request.QueryString["appointmentId"], out appointmentId);
            var records = _contextDB.MedicalRecords.Include("Appointments.Doctors.Users").Include("DiagnosticScans")
                .Where(x => x.Appointments.PatientId == _patientId && x.Appointments.Status == AppointmentStatus.Completed);
            if (filter) records = records.Where(x => x.AppointmentId == appointmentId);
            var rows = records.OrderByDescending(x => x.Appointments.ScheduledAt).ToList().Select(x => new RecordView
            {
                ScheduledAt = x.Appointments.ScheduledAt, DoctorName = x.Appointments.Doctors.Users.FullName,
                DiagnosisNotes = x.DiagnosisNotes, Prescription = x.Prescription,
                Scans = x.DiagnosticScans.Where(s => s.Status == ScanStatus.Approved).OrderByDescending(s => s.ScannedAt).Select(s => new ScanView { ImagePath = SafeScanPath(s.ImagePath), AiLabel = s.AiLabel, Confidence = s.Confidence, DoctorConclusion = s.DoctorConclusion }).ToList()
            }).ToList();
            rptRecords.DataSource = rows; rptRecords.DataBind();
            lblNoRecords.Visible = rows.Count == 0 && !filter;
            if (filter && rows.Count == 0) { lblMsg.CssClass = "alert alert-info d-block"; lblMsg.Text = Server.HtmlEncode("Không tìm thấy bệnh án đã hoàn tất."); }
        }
        // Chỉ hiện ảnh trong thư mục ảnh X-quang dự án.
        private string SafeScanPath(string path) { return !string.IsNullOrWhiteSpace(path) && path.StartsWith("~/Uploads/xray/", StringComparison.OrdinalIgnoreCase) && !path.Contains("..") ? path : "~/Content/image-placeholder.svg"; }
        // Dữ liệu an toàn đã lọc để hiển thị cho bệnh nhân.
        private sealed class RecordView { public DateTime ScheduledAt { get; set; } public string DoctorName { get; set; } public string DiagnosisNotes { get; set; } public string Prescription { get; set; } public List<ScanView> Scans { get; set; } }
        // Chỉ chứa các trường công khai của lượt đã duyệt.
        private sealed class ScanView { public string ImagePath { get; set; } public string AiLabel { get; set; } public double Confidence { get; set; } public string DoctorConclusion { get; set; } }
    }
}
