using System;
using System.Linq;
using System.Web;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmNewsDetail : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        // Tải một tin công khai theo mã số hợp lệ.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return; int id;
            if (!int.TryParse(Request.QueryString["id"], out id) || id <= 0) { pnlNotFound.Visible = true; return; }
            var item = _contextDB.News.FirstOrDefault(x => x.NewsId == id);
            if (item == null) { pnlNotFound.Visible = true; return; }
            pnlArticle.Visible = true; lblTitle.Text = Server.HtmlEncode(item.Title); lblSummary.Text = Server.HtmlEncode(item.Summary ?? ""); lblPostedAt.Text = Server.HtmlEncode(item.PostedAt.ToString("dd/MM/yyyy HH:mm"));
            string encoded = Server.HtmlEncode(item.Content ?? ""); litContent.Text = encoded.Replace("\r\n", "\n").Replace("\r", "\n").Replace("\n", "<br />");
        }
    }
}
