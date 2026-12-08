using System;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class FrmTemplate : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();

        protected void Page_Load(object sender, EventArgs e)
        {
            try
            {
                using (var db = new ClinicDB())
                {
                    bool ok = db.Database.Exists();
                    Response.Write("Kết nối: " + (ok ? "OK" : "KHÔNG thấy ClinicDB"));
                }
            }
            catch (Exception ex)
            {
                Response.Write("Lỗi: " + ex.Message);
            }
        }
    }
}
