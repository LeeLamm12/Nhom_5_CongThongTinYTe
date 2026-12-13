using System;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;
using System.Data.Entity;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class FrmDoctorAppointments : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();

        // Chặn khách/người không phải bác sĩ và nạp bộ lọc lần đầu.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null)
            {
                Response.Redirect("~/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            if ((Session["Role"] as string) != Roles.Doctor)
            {
                Response.Redirect("~/FrmAccessDenied.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            if (GetDoctorId() <= 0)
            {
                Response.Redirect("~/FrmAccessDenied.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                BindStatuses();
                ViewState["SearchFilter"] = string.Empty;
                ViewState["DateFilter"] = string.Empty;
                ViewState["StatusFilter"] = string.Empty;
                ViewState["SortExpression"] = "ScheduledAt";
                ViewState["SortDirection"] = "Ascending";
                BindGrid();
            }
        }

        // Nạp các trạng thái hợp lệ để lọc.
        private void BindStatuses()
        {
            ddlStatus.Items.Clear();
            ddlStatus.Items.Add(new ListItem("Tất cả", string.Empty));
            ddlStatus.Items.Add(new ListItem("Chờ xác nhận", AppointmentStatus.Pending));
            ddlStatus.Items.Add(new ListItem("Đã xác nhận", AppointmentStatus.Confirmed));
            ddlStatus.Items.Add(new ListItem("Hoàn tất", AppointmentStatus.Completed));
            ddlStatus.Items.Add(new ListItem("Đã hủy", AppointmentStatus.Cancelled));
        }

        // Lưu bộ lọc vào ViewState và đưa lưới về trang đầu.
        protected void btnFilter_Click(object sender, EventArgs e)
        {
            ViewState["SearchFilter"] = (txtSearch.Text ?? string.Empty).Trim();
            ViewState["DateFilter"] = txtDate.Text ?? string.Empty;
            ViewState["StatusFilter"] = ddlStatus.SelectedValue;
            gvAppointments.PageIndex = 0;
            BindGrid();
        }

        // Truy vấn lịch chỉ thuộc bác sĩ đăng nhập, có áp dụng bộ lọc/sắp xếp.
        private void BindGrid()
        {
            int doctorId = GetDoctorId();
            var query = _contextDB.Appointments.Where(x => x.DoctorId == doctorId);
            string search = ViewState["SearchFilter"] as string;
            string status = ViewState["StatusFilter"] as string;
            string dateText = ViewState["DateFilter"] as string;

            if (!string.IsNullOrWhiteSpace(search))
                query = query.Where(x => x.Patients.User.FullName.Contains(search));
            if (IsKnownStatus(status))
                query = query.Where(x => x.Status == status);
            DateTime date;
            if (DateTime.TryParseExact(dateText, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out date))
            {
                DateTime dayStart = date.Date;
                DateTime dayEnd = dayStart.AddDays(1);
                query = query.Where(x => x.ScheduledAt >= dayStart && x.ScheduledAt < dayEnd);
            }

            string sort = ViewState["SortExpression"] as string;
            bool ascending = (ViewState["SortDirection"] as string) != "Descending";
            IOrderedQueryable<Appointments> ordered;
            switch (sort)
            {
                case "PatientName":
                    ordered = ascending ? query.OrderBy(x => x.Patients.User.FullName) : query.OrderByDescending(x => x.Patients.User.FullName);
                    break;
                case "Status":
                    ordered = ascending ? query.OrderBy(x => x.Status).ThenBy(x => x.ScheduledAt) : query.OrderByDescending(x => x.Status).ThenByDescending(x => x.ScheduledAt);
                    break;
                default:
                    ordered = ascending ? query.OrderBy(x => x.ScheduledAt) : query.OrderByDescending(x => x.ScheduledAt);
                    break;
            }

            gvAppointments.DataSource = ordered.Select(x => new AppointmentRow
            {
                AppointmentId = x.AppointmentId,
                ScheduledAt = x.ScheduledAt,
                PatientName = x.Patients.User.FullName,
                ServiceName = x.Services.Name,
                Status = x.Status,
                Notes = x.Notes,
                CancelReason = x.CancelReason,
                HasMedicalRecord = x.MedicalRecords.Any()
            }).ToList();
            gvAppointments.DataBind();
        }

        // Giữ bộ lọc khi chuyển trang.
        protected void gvAppointments_PageIndexChanging(object sender, GridViewPageEventArgs e)
        {
            gvAppointments.PageIndex = e.NewPageIndex;
            BindGrid();
        }

        // Đổi chiều sắp xếp theo ngày, bệnh nhân hoặc trạng thái.
        protected void gvAppointments_Sorting(object sender, GridViewSortEventArgs e)
        {
            string requested = e.SortExpression;
            if (requested != "ScheduledAt" && requested != "PatientName" && requested != "Status") return;
            string current = ViewState["SortExpression"] as string;
            string direction = ViewState["SortDirection"] as string;
            ViewState["SortDirection"] = current == requested && direction == "Ascending" ? "Descending" : "Ascending";
            ViewState["SortExpression"] = requested;
            gvAppointments.PageIndex = 0;
            BindGrid();
        }

        // Xử lý xác nhận/hoàn tất/hủy sau khi tải lại lịch thuộc đúng bác sĩ.
        protected void gvAppointments_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (e.CommandName != "Confirm" && e.CommandName != "Complete" && e.CommandName != "CancelAppointment") return;
            if (e.CommandName == "CancelAppointment" && !Page.IsValid) return;

            int appointmentId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument, CultureInfo.InvariantCulture), out appointmentId))
            {
                ShowMessage("Lịch hẹn không hợp lệ.", true);
                return;
            }

            int doctorId = GetDoctorId();
            var appointment = _contextDB.Appointments
                .Include("MedicalRecords.DiagnosticScans")
                .FirstOrDefault(x => x.AppointmentId == appointmentId && x.DoctorId == doctorId);
            if (appointment == null)
            {
                ShowMessage("Không tìm thấy lịch hẹn.", true);
                BindGrid();
                return;
            }

            var record = appointment.MedicalRecords.FirstOrDefault();
            if (e.CommandName == "Confirm")
            {
                if (appointment.Status != AppointmentStatus.Pending)
                {
                    ShowMessage("Chỉ lịch đang chờ xác nhận mới được xác nhận.", true);
                    BindGrid();
                    return;
                }
                appointment.Status = AppointmentStatus.Confirmed;
            }
            else if (e.CommandName == "Complete")
            {
                if (appointment.Status != AppointmentStatus.Confirmed)
                {
                    ShowMessage("Chỉ lịch đã xác nhận mới được hoàn tất.", true);
                    BindGrid();
                    return;
                }
                if (record == null)
                {
                    ShowMessage("Cần tạo bệnh án trước khi hoàn tất lịch.", true);
                    BindGrid();
                    return;
                }
                if (record.DiagnosticScans.Any(x => x.Status == ScanStatus.PendingReview))
                {
                    ShowMessage("Còn lượt chẩn đoán đang chờ duyệt.", true);
                    BindGrid();
                    return;
                }
                record.IsLocked = true;
                record.UpdatedAt = Helper.Now;
                appointment.Status = AppointmentStatus.Completed;
            }
            else if (e.CommandName == "CancelAppointment")
            {
                if ((appointment.Status != AppointmentStatus.Pending && appointment.Status != AppointmentStatus.Confirmed) || record != null)
                {
                    ShowMessage("Lịch này không thể hủy vì trạng thái không hợp lệ hoặc đã có bệnh án.", true);
                    BindGrid();
                    return;
                }
                string reason = (txtCancelReason.Text ?? string.Empty).Trim();
                if (reason.Length == 0)
                {
                    ShowMessage("Hãy nhập lý do hủy lịch.", true);
                    BindGrid();
                    return;
                }
                appointment.Status = AppointmentStatus.Cancelled;
                appointment.CancelReason = reason.Length > 300 ? reason.Substring(0, 300) : reason;
                appointment.CancelledBy = CancelledBy.Doctor;
            }

            try
            {
                _contextDB.SaveChanges();
                ShowMessage("Đã cập nhật lịch hẹn.", false);
            }
            catch (Exception)
            {
                ShowMessage("Không thể cập nhật lịch hẹn lúc này. Vui lòng thử lại.", true);
            }
            BindGrid();
        }

        // Hiển thị thông báo đã mã hóa, không lộ lỗi CSDL.
        private void ShowMessage(string message, bool isError)
        {
            lblMsg.CssClass = isError ? "alert alert-danger d-block" : "alert alert-success d-block";
            lblMsg.Text = Server.HtmlEncode(message);
        }

        // Tra mã hồ sơ bác sĩ từ tài khoản đang đăng nhập.
        private int GetDoctorId()
        {
            if (!(Session["User"] is int)) return 0;
            int userId = (int)Session["User"];
            return _contextDB.Doctors.Where(x => x.UserId == userId).Select(x => x.DoctorId).FirstOrDefault();
        }

        // Chỉ áp dụng bộ lọc nếu giá trị khớp hằng trạng thái.
        private static bool IsKnownStatus(string status)
        {
            return status == AppointmentStatus.Pending || status == AppointmentStatus.Confirmed
                || status == AppointmentStatus.Completed || status == AppointmentStatus.Cancelled;
        }

        // Hiện nút xác nhận cho lịch đang chờ.
        protected bool CanConfirm(object status) { return Convert.ToString(status) == AppointmentStatus.Pending; }
        // Hiện nút hoàn tất cho lịch đã xác nhận.
        protected bool CanComplete(object status) { return Convert.ToString(status) == AppointmentStatus.Confirmed; }
        // Hiện nút hủy khi chưa hoàn tất và chưa có bệnh án.
        protected bool CanCancel(object status, object hasRecord)
        {
            string value = Convert.ToString(status);
            return (value == AppointmentStatus.Pending || value == AppointmentStatus.Confirmed) && !Convert.ToBoolean(hasRecord);
        }
        // Hiện link bệnh án khi lịch đã xác nhận/hoàn tất.
        protected bool CanOpenRecord(object status)
        {
            string value = Convert.ToString(status);
            return value == AppointmentStatus.Confirmed || value == AppointmentStatus.Completed;
        }

        private sealed class AppointmentRow
        {
            public int AppointmentId { get; set; }
            public DateTime ScheduledAt { get; set; }
            public string PatientName { get; set; }
            public string ServiceName { get; set; }
            public string Status { get; set; }
            public string Notes { get; set; }
            public string CancelReason { get; set; }
            public bool HasMedicalRecord { get; set; }
        }
    }
}
