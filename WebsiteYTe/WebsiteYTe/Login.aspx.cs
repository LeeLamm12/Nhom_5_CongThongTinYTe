using System;
using System.Linq;
using System.Web;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Request.Cookies["RememberEmail"] != null)
            {
                txtEmail.Text = Request.Cookies["RememberEmail"].Value;
                chkRemember.Checked = true;
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;
            string email = txtEmail.Text.Trim();
            using (var db = new ClinicDB())
            {
                var user = db.Users.FirstOrDefault(x => x.Email == email);
                if (user == null) { lblMsg.Text = "Sai email hoặc mật khẩu."; return; }
                if (user.LockoutUntil > Helper.Now) { lblMsg.Text = "Sai quá nhiều lần. Thử lại sau ít phút."; return; }

                if (user.PasswordHash != Helper.Hash(user.PasswordSalt, txtMK.Text))
                {
                    lblMsg.Text = "Sai email hoặc mật khẩu.";
                    if (++user.FailedLoginCount >= 5)   // BR-33
                    {
                        user.LockoutUntil = Helper.Now.AddMinutes(5);
                        user.FailedLoginCount = 0;
                        lblMsg.Text = "Sai 5 lần, tạm khóa đăng nhập 5 phút.";
                    }
                    db.SaveChanges();
                    return;
                }
                if (user.IsLocked) { lblMsg.Text = "Tài khoản đã bị khóa."; return; }

                user.FailedLoginCount = 0;
                user.LockoutUntil = null;
                db.SaveChanges();

                // BR-32: chỉ lưu email
                Response.Cookies.Add(new HttpCookie("RememberEmail", chkRemember.Checked ? user.Email : "")
                { HttpOnly = true, Expires = Helper.Now.AddDays(chkRemember.Checked ? 7 : -1) });

                Session["User"] = user.UserId;
                Session["Role"] = user.Role;
                Session["FullName"] = user.FullName;
                Response.Redirect("Default.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
        }
    }
}
