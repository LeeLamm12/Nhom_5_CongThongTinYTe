using System;
using System.Linq;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class Register : System.Web.UI.Page
    {
        protected void btnRegister_Click(object sender, EventArgs e)
        {
            if (!IsValid) return;
            string email = txtEmail.Text.Trim();
            using (var db = new ClinicDB())
            {
                if (db.Users.Any(x => x.Email == email)) { lblMsg.Text = "Email đã được dùng."; return; }
                string salt = Guid.NewGuid().ToString();
                var user = new User
                {
                    Email = email,
                    FullName = txtHoTen.Text.Trim(),
                    Role = Roles.Patient,
                    PasswordSalt = salt,
                    PasswordHash = Helper.Hash(salt, txtMK.Text)
                };
                db.Patients.Add(new Patient { User = user });
                db.SaveChanges();
            }
            Response.Redirect("Login.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
            return;
        }
    }
}
