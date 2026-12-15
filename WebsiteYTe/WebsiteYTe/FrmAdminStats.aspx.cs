using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Web;
using System.Data.Entity;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
    public partial class FrmAdminStats : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();

        // Định dạng số kiểu Việt Nam (500.000) dùng chung cho ô chỉ số, biểu đồ và tooltip.
        private static readonly CultureInfo Vi = new CultureInfo("vi-VN");

        // Chỉ quản trị viên được xem số liệu tổng hợp.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if ((Session["Role"] as string) != Roles.Admin) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
            if (!IsPostBack) BindFilters();
            BindStats();
            BindRevenue();
        }

        // Nạp lựa chọn kỳ báo cáo và danh sách năm có dữ liệu.
        private void BindFilters()
        {
            ddlPeriod.Items.Add(new System.Web.UI.WebControls.ListItem("Theo tháng", "month"));
            ddlPeriod.Items.Add(new System.Web.UI.WebControls.ListItem("Theo quý", "quarter"));
            ddlPeriod.Items.Add(new System.Web.UI.WebControls.ListItem("Theo năm", "year"));
            int nowYear = Helper.Now.Year, minYear = nowYear, maxYear = nowYear;
            if (_contextDB.Appointments.Any())
            {
                minYear = Math.Min(minYear, _contextDB.Appointments.Min(x => x.ScheduledAt).Year);
                maxYear = Math.Max(maxYear, _contextDB.Appointments.Max(x => x.ScheduledAt).Year);
            }
            for (int y = maxYear; y >= minYear; y--)
                ddlYear.Items.Add(new System.Web.UI.WebControls.ListItem(y.ToString(CultureInfo.InvariantCulture), y.ToString(CultureInfo.InvariantCulture)));
            System.Web.UI.WebControls.ListItem current = ddlYear.Items.FindByValue(nowYear.ToString(CultureInfo.InvariantCulture));
            if (current != null) ddlYear.SelectedValue = current.Value;
        }

        protected void btnApply_Click(object sender, EventArgs e) { /* Page_Load đã nạp lại theo lựa chọn mới. */ }

        // Đổi mã trạng thái lưu trong CSDL sang chữ tiếng Việt để hiển thị. Không đổi giá trị đang lưu.
        private static string StatusText(string status)
        {
            if (status == AppointmentStatus.Pending) return "Chờ xác nhận";
            if (status == AppointmentStatus.Confirmed) return "Đã xác nhận";
            if (status == AppointmentStatus.Completed) return "Hoàn tất";
            if (status == AppointmentStatus.Cancelled) return "Đã hủy";
            if (status == ScanStatus.PendingReview) return "Chờ duyệt";
            if (status == ScanStatus.Approved) return "Đã duyệt";
            if (status == ScanStatus.Rejected) return "Đã bác bỏ";
            return status;
        }

        // Tạo bốn bảng tổng hợp và biểu đồ tương ứng, không kèm dữ liệu cá nhân.
        private void BindStats()
        {
            var appointmentCounts = _contextDB.Appointments.GroupBy(x => x.Status).Select(g => new { Status = g.Key, Count = g.Count() }).ToList();
            var statuses = new[] { AppointmentStatus.Pending, AppointmentStatus.Confirmed, AppointmentStatus.Completed, AppointmentStatus.Cancelled };
            var byStatus = statuses.Select(s => new { Status = StatusText(s), Count = appointmentCounts.Where(x => x.Status == s).Select(x => x.Count).FirstOrDefault() }).ToList();
            gvByStatus.DataSource = byStatus; gvByStatus.DataBind();
            litStatusChart.Text = BuildBars(byStatus.Select(x => new Bar { Label = x.Status, Value = x.Count }).ToList(), "");

            var byDate = _contextDB.Appointments.GroupBy(x => DbFunctions.TruncateTime(x.ScheduledAt)).Select(g => new { Date = g.Key, Count = g.Count() }).OrderBy(x => x.Date).ToList();
            gvByDate.DataSource = byDate; gvByDate.DataBind();
            litDateChart.Text = BuildColumns(byDate.Select(x => new Bar { Label = x.Date.HasValue ? x.Date.Value.ToString("dd/MM", CultureInfo.InvariantCulture) : "", Value = x.Count }).ToList(), "{0}", 140);

            var byDept = _contextDB.Doctors.GroupBy(x => x.Departments.Name).Select(g => new { Department = g.Key, DoctorCount = g.Count() }).OrderBy(x => x.Department).ToList();
            gvDoctorsByDepartment.DataSource = byDept; gvDoctorsByDepartment.DataBind();
            litDeptChart.Text = BuildBars(byDept.Select(x => new Bar { Label = x.Department, Value = x.DoctorCount }).ToList(), "");

            var scanCounts = _contextDB.DiagnosticScans.GroupBy(x => x.Status).Select(g => new { Status = g.Key, Count = g.Count() }).ToList();
            var scanStatuses = new[] { ScanStatus.PendingReview, ScanStatus.Approved, ScanStatus.Rejected };
            var byScan = scanStatuses.Select(s => new { Status = StatusText(s), Count = scanCounts.Where(x => x.Status == s).Select(x => x.Count).FirstOrDefault() }).ToList();
            gvScansByStatus.DataSource = byScan; gvScansByStatus.DataBind();
            litScanChart.Text = BuildBars(byScan.Select(x => new Bar { Label = x.Status, Value = x.Count }).ToList(), "");
        }

        // Tổng hợp lịch hẹn và doanh thu theo kỳ đã chọn.
        private void BindRevenue()
        {
            List<PeriodRow> rows = GetPeriodRows();
            // Bảng chỉ liệt kê kỳ có lịch hẹn; biểu đồ cột bên trên vẫn đủ các kỳ.
            gvRevenue.DataSource = rows.Where(x => x.Total > 0).ToList(); gvRevenue.DataBind();
            int total = rows.Sum(x => x.Total), completed = rows.Sum(x => x.Completed);
            decimal revenue = rows.Sum(x => x.Revenue);
            lblKpiTotal.Text = total.ToString("N0", Vi);
            lblKpiCompleted.Text = completed.ToString("N0", Vi);
            lblKpiRate.Text = total == 0 ? "0%" : Math.Round(completed * 100.0 / total).ToString("0", CultureInfo.InvariantCulture) + "%";
            lblKpiRevenue.Text = revenue.ToString("N0", Vi);
            string period = ddlPeriod.SelectedValue;
            lblRevenueTitle.Text = period == "year" ? "Doanh thu theo năm" : (period == "quarter" ? "Doanh thu theo quý, năm " : "Doanh thu theo tháng, năm ") + (period == "year" ? "" : ddlYear.SelectedValue);
            litRevenueChart.Text = BuildColumns(rows.Select(x => new Bar { Label = x.Label, Value = x.Revenue }).ToList(), "{0:N0} ₫", 220);
        }

        // Gom lịch hẹn theo tháng, quý hoặc năm; doanh thu chỉ tính lịch Hoàn tất.
        private List<PeriodRow> GetPeriodRows()
        {
            string period = ddlPeriod.SelectedValue;
            int year;
            if (!int.TryParse(ddlYear.SelectedValue, out year)) year = Helper.Now.Year;
            var query = _contextDB.Appointments.AsQueryable();
            if (period != "year")
            {
                DateTime start = new DateTime(year, 1, 1), end = start.AddYears(1);
                query = query.Where(x => x.ScheduledAt >= start && x.ScheduledAt < end);
            }
            var data = query.Select(x => new { x.ScheduledAt, x.Status, Price = x.Services.Price }).ToList();

            var rows = new List<PeriodRow>();
            if (period == "month")
                for (int m = 1; m <= 12; m++) rows.Add(Summarize("Tháng " + m, data.Where(x => x.ScheduledAt.Month == m).Select(x => new Item { Status = x.Status, Price = x.Price })));
            else if (period == "quarter")
                for (int q = 1; q <= 4; q++) rows.Add(Summarize("Quý " + q, data.Where(x => (x.ScheduledAt.Month - 1) / 3 + 1 == q).Select(x => new Item { Status = x.Status, Price = x.Price })));
            else
                foreach (int y in data.Select(x => x.ScheduledAt.Year).Distinct().OrderBy(y => y))
                    rows.Add(Summarize("Năm " + y, data.Where(x => x.ScheduledAt.Year == y).Select(x => new Item { Status = x.Status, Price = x.Price })));
            return rows;
        }

        private static PeriodRow Summarize(string label, IEnumerable<Item> items)
        {
            var list = items.ToList();
            return new PeriodRow
            {
                Label = label,
                Total = list.Count,
                Completed = list.Count(x => x.Status == AppointmentStatus.Completed),
                Cancelled = list.Count(x => x.Status == AppointmentStatus.Cancelled),
                Revenue = list.Where(x => x.Status == AppointmentStatus.Completed).Sum(x => x.Price)
            };
        }

        // Xuất bảng doanh thu theo kỳ ra CSV (UTF-8 có BOM để Excel đọc đúng tiếng Việt).
        protected void btnExport_Click(object sender, EventArgs e)
        {
            List<PeriodRow> rows = GetPeriodRows();
            var sb = new StringBuilder();
            sb.AppendLine("Ky,Tong lich,Hoan tat,Da huy,Doanh thu (VND)");
            foreach (var r in rows)
                sb.AppendLine(string.Join(",", r.Label, r.Total.ToString(CultureInfo.InvariantCulture), r.Completed.ToString(CultureInfo.InvariantCulture), r.Cancelled.ToString(CultureInfo.InvariantCulture), r.Revenue.ToString("0", CultureInfo.InvariantCulture)));
            string fileName = "doanh-thu-" + ddlPeriod.SelectedValue + (ddlPeriod.SelectedValue == "year" ? "" : "-" + ddlYear.SelectedValue) + ".csv";
            byte[] bytes = new UTF8Encoding(true).GetPreamble().Concat(new UTF8Encoding(false).GetBytes(sb.ToString())).ToArray();
            Response.Clear();
            Response.ContentType = "text/csv";
            Response.AddHeader("Content-Disposition", "attachment; filename=" + fileName);
            Response.BinaryWrite(bytes);
            Response.Flush();
            Response.SuppressContent = true;
            Context.ApplicationInstance.CompleteRequest();
        }

        // Biểu đồ thanh ngang: nhãn đã mã hóa, độ rộng là số nguyên phần trăm.
        private static string BuildBars(List<Bar> bars, string unit)
        {
            if (bars.Count == 0 || bars.All(b => b.Value == 0)) return "<div class='clinic-empty'>Chưa có dữ liệu.</div>";
            decimal max = bars.Max(b => b.Value);
            var sb = new StringBuilder("<div class='clinic-bars'>");
            foreach (var b in bars)
            {
                int width = (int)Math.Round(b.Value * 100 / max);
                if (b.Value > 0 && width < 2) width = 2;
                sb.Append("<div class='clinic-bar-row'><span class='clinic-bar-label'>").Append(HttpUtility.HtmlEncode(b.Label))
                  .Append("</span><span class='clinic-bar-track'><span class='clinic-bar-fill' style='width:").Append(width.ToString(CultureInfo.InvariantCulture))
                  .Append("%'></span></span><span class='clinic-bar-value'>").Append(b.Value.ToString("N0", Vi)).Append(unit).Append("</span></div>");
            }
            return sb.Append("</div>").ToString();
        }

        // Biểu đồ cột: chiều cao là số nguyên phần trăm, giá trị đầy đủ nằm trong tooltip.
        private static string BuildColumns(List<Bar> bars, string tooltipFormat, int heightPx)
        {
            if (bars.Count == 0 || bars.All(b => b.Value == 0)) return "<div class='clinic-empty'>Chưa có dữ liệu.</div>";
            decimal max = bars.Max(b => b.Value);
            var sb = new StringBuilder("<div class='clinic-columns' style='height:" + heightPx.ToString(CultureInfo.InvariantCulture) + "px'>");
            foreach (var b in bars)
            {
                int height = (int)Math.Round(b.Value * 100 / max);
                if (b.Value > 0 && height < 2) height = 2;
                string tip = HttpUtility.HtmlAttributeEncode(b.Label + ": " + string.Format(Vi, tooltipFormat, b.Value));
                sb.Append("<div class='clinic-col' title='").Append(tip).Append("'><span class='clinic-col-fill' style='height:").Append(height.ToString(CultureInfo.InvariantCulture))
                  .Append("%'></span><span class='clinic-col-label'>").Append(HttpUtility.HtmlEncode(b.Label)).Append("</span></div>");
            }
            return sb.Append("</div>").ToString();
        }

        private sealed class Bar { public string Label { get; set; } public decimal Value { get; set; } }
        private sealed class Item { public string Status { get; set; } public decimal Price { get; set; } }
        public sealed class PeriodRow
        {
            public string Label { get; set; }
            public int Total { get; set; }
            public int Completed { get; set; }
            public int Cancelled { get; set; }
            public decimal Revenue { get; set; }
        }
    }
}