using System;
using System.Collections.Generic;
using System.Linq;
using System.Data.Entity;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
 public partial class FrmAdminStats : System.Web.UI.Page
 {
  private ClinicDB _contextDB = new ClinicDB();
  // Chỉ quản trị viên được xem số liệu tổng hợp.
  protected void Page_Load(object sender, EventArgs e) { if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; } if ((Session["Role"] as string) != Roles.Admin) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; } if (!IsPostBack) BindStats(); }
  // Tạo bốn bảng tổng hợp không kèm dữ liệu cá nhân.
  private void BindStats()
  {
   var appointmentCounts = _contextDB.Appointments.GroupBy(x => x.Status).Select(g => new { Status = g.Key, Count = g.Count() }).ToList(); var statuses = new[] { AppointmentStatus.Pending, AppointmentStatus.Confirmed, AppointmentStatus.Completed, AppointmentStatus.Cancelled }; gvByStatus.DataSource = statuses.Select(s => new { Status = s, Count = appointmentCounts.Where(x => x.Status == s).Select(x => x.Count).FirstOrDefault() }).ToList(); gvByStatus.DataBind();
   gvByDate.DataSource = _contextDB.Appointments.GroupBy(x => DbFunctions.TruncateTime(x.ScheduledAt)).Select(g => new { Date = g.Key, Count = g.Count() }).OrderBy(x => x.Date).ToList(); gvByDate.DataBind();
   gvDoctorsByDepartment.DataSource = _contextDB.Doctors.GroupBy(x => x.Departments.Name).Select(g => new { Department = g.Key, DoctorCount = g.Count() }).OrderBy(x => x.Department).ToList(); gvDoctorsByDepartment.DataBind();
   var scanCounts = _contextDB.DiagnosticScans.GroupBy(x => x.Status).Select(g => new { Status = g.Key, Count = g.Count() }).ToList(); var scanStatuses = new[] { ScanStatus.PendingReview, ScanStatus.Approved, ScanStatus.Rejected }; gvScansByStatus.DataSource = scanStatuses.Select(s => new { Status = s, Count = scanCounts.Where(x => x.Status == s).Select(x => x.Count).FirstOrDefault() }).ToList(); gvScansByStatus.DataBind();
  }
 }
}
