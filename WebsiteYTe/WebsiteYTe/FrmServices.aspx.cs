using System;
using System.Linq;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class FrmServices : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();

        // Thứ tự hiển thị các loại dịch vụ; loại nào không có trong danh sách sẽ nằm sau, "Khác" nằm cuối.
        private static readonly string[] CategoryOrder =
            { "Khám bệnh", "Chẩn đoán hình ảnh", "Xét nghiệm", "Tư vấn", "Tiêm chủng", "Gói khám" };

        protected int TotalCount { get; private set; }

        // Hiển thị dịch vụ công khai đang được kích hoạt, chia theo loại.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (IsPostBack) return;

            var rows = _contextDB.Services
                .Where(x => x.IsActive)
                .OrderBy(x => x.Name)
                .Select(x => new { x.Name, x.Description, x.Price, x.Category })
                .ToList();

            TotalCount = rows.Count;

            var groups = rows
                .GroupBy(x => string.IsNullOrWhiteSpace(x.Category) ? "Khác" : x.Category.Trim())
                .Select(g => new { Category = g.Key, Count = g.Count(), Items = g.ToList() })
                .OrderBy(g => g.Category == "Khác" ? 1000 : (Array.IndexOf(CategoryOrder, g.Category) < 0 ? 999 : Array.IndexOf(CategoryOrder, g.Category)))
                .ThenBy(g => g.Category)
                .ToList();

            rptChips.DataSource = groups; rptChips.DataBind();
            rptCategories.DataSource = groups; rptCategories.DataBind();

            phServices.Visible = rows.Count > 0;
            lblEmpty.Visible = rows.Count == 0;
        }
    }
}