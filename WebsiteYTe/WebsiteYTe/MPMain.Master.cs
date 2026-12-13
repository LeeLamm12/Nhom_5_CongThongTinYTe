using System;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class MPMain : System.Web.UI.MasterPage
    {
        // Kiểm tra ở Init để chạy TRƯỚC Page_Load và sự kiện nút của trang con
        protected void Page_Init(object sender, EventArgs e)
        {
            if (Session["User"] == null) return;
            using (var db = new ClinicDB())
            {
                var user = db.Users.Find((int)Session["User"]);
                if (user == null || user.IsLocked)   // BR-23
                {
                    Session.Abandon();
                    Response.Redirect("~/Login.aspx", true);
                    return;
                }
            }
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            bool signedIn = Session["User"] != null;
            string role = Session["Role"] as string;
            pnlPatient.Visible = role == Roles.Patient;
            pnlDoctor.Visible = role == Roles.Doctor;
            pnlAdmin.Visible = role == Roles.Admin;
            hplLogin.Visible = !signedIn;
            hplProfile.Visible = btnLogout.Visible = signedIn;
            hplProfile.Text = Server.HtmlEncode(Session["FullName"] as string);
        }

        protected void btnLogout_Click(object sender, EventArgs e)
        {
            Session.Abandon();
            Response.Redirect("~/Login.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
            return;
        }
    }
}
