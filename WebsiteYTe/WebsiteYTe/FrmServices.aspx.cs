using System;
using System.Linq;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmServices : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        // Hiển thị dịch vụ công khai đang được kích hoạt.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                var rows = _contextDB.Services.Where(x => x.IsActive).OrderBy(x => x.Name).Select(x => new { x.Name, x.Description, x.Price }).ToList();
                rptServices.DataSource = rows; rptServices.DataBind(); lblEmpty.Visible = rows.Count == 0;
            }
        }
    }
}
