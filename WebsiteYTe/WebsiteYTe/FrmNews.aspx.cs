using System;
using System.Linq;
using System.Web.UI.WebControls;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmNews : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        // Khởi tạo bộ lọc tin tức cho khách xem.
        protected void Page_Load(object sender, EventArgs e) { if (!IsPostBack) { ViewState["Search"] = ""; BindNews(); } }
        // Nạp tin mới nhất, giữ bộ lọc khi đổi trang.
        private void BindNews()
        {
            string search = ViewState["Search"] as string ?? ""; var q = _contextDB.News.AsQueryable();
            if (!string.IsNullOrWhiteSpace(search)) q = q.Where(x => x.Title.Contains(search));
            lsvNews.DataSource = q.OrderByDescending(x => x.PostedAt).Select(x => new { x.NewsId, x.Title, x.Summary, x.PostedAt }).ToList(); lsvNews.DataBind();
        }
        // Lưu từ khóa và quay về trang đầu.
        protected void btnSearch_Click(object sender, EventArgs e) { ViewState["Search"] = txtSearch.Text.Trim(); dpNews.SetPageProperties(0, dpNews.PageSize, false); BindNews(); }
        // Nạp dữ liệu sau khi DataPager thay đổi trang.
        protected void dpNews_PagePropertiesChanging(object sender, PagePropertiesChangingEventArgs e) { dpNews.SetPageProperties(e.StartRowIndex, e.MaximumRows, false); BindNews(); }
    }
}
