using System;
using System.Linq;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class FrmTemplate : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        private const string RequiredRole = Roles.Patient;   // Patient / Doctor / Admin
        private int _userId;

        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null)
            {
                Response.Redirect("~/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            if ((Session["Role"] as string) != RequiredRole)
            {
                Response.Redirect("~/FrmAccessDenied.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            _userId = (int)Session["User"];

            if (!IsPostBack)
            {
                // Nạp dữ liệu lần đầu tại đây
            }
        }
        // Lớp 3 (sở hữu): luôn lọc thêm theo _userId, ví dụ
        // _contextDB.Appointments.FirstOrDefault(x => x.AppointmentId == id && x.PatientId == patientId);
    }
}