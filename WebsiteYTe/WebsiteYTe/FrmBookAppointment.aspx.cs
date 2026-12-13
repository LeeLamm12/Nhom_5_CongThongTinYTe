using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Data.Entity.Infrastructure;
using System.Globalization;
using System.Linq;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class FrmBookAppointment : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();

        // Kiểm tra đăng nhập/vai trò rồi nạp dữ liệu ban đầu.
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["User"] == null)
            {
                Response.Redirect("~/Login.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            if ((Session["Role"] as string) != Roles.Patient)
            {
                Response.Redirect("~/FrmAccessDenied.aspx", false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            if (!IsPostBack)
            {
                txtDate.Text = Helper.Today.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
                LoadDoctor();
                BindServices();
                BindAvailableTimes();
            }
        }

        // Tải bác sĩ theo QueryString và chặn bác sĩ không tồn tại/đang khóa.
        private void LoadDoctor()
        {
            int doctorId;
            if (!int.TryParse(Request.QueryString["doctorId"], out doctorId) || doctorId <= 0)
            {
                ShowUnavailable("Không tìm thấy bác sĩ.");
                return;
            }

            var doctor = _contextDB.Doctors
                .Include("Users")
                .Include("Departments")
                .FirstOrDefault(x => x.DoctorId == doctorId && !x.Users.IsLocked);
            if (doctor == null)
            {
                ShowUnavailable("Bác sĩ không tồn tại hoặc hiện không nhận đặt lịch.");
                return;
            }

            ViewState["DoctorId"] = doctor.DoctorId;
            lblDoctorName.Text = Server.HtmlEncode(doctor.Users.FullName);
            lblDepartment.Text = Server.HtmlEncode(doctor.Departments.Name);
            lblSpecialty.Text = Server.HtmlEncode(doctor.Specialty);
            pnlBooking.Visible = true;
        }

        // Hiện thông báo khi không thể đặt lịch với bác sĩ đã chọn.
        private void ShowUnavailable(string message)
        {
            pnlBooking.Visible = false;
            pnlUnavailable.Visible = true;
            lblUnavailable.Text = Server.HtmlEncode(message);
        }

        // Nạp các dịch vụ đang hoạt động theo tên.
        private void BindServices()
        {
            ddlService.Items.Clear();
            ddlService.Items.Add(new ListItem("-- Chọn dịch vụ --", string.Empty));
            foreach (var service in _contextDB.Services.Where(x => x.IsActive).OrderBy(x => x.Name).ToList())
            {
                ddlService.Items.Add(new ListItem(service.Name + " – " + service.Price.ToString("N0", CultureInfo.GetCultureInfo("vi-VN")) + " đ", service.ServiceId.ToString(CultureInfo.InvariantCulture)));
            }
        }

        // Nạp khung giờ 30 phút và bỏ các lịch đã bận của bác sĩ/bệnh nhân.
        private void BindAvailableTimes()
        {
            ddlTime.Items.Clear();
            ddlTime.Items.Add(new ListItem("-- Chọn giờ --", string.Empty));

            int doctorId = GetDoctorId();
            int patientId = GetPatientId();
            DateTime date;
            if (doctorId <= 0 || patientId <= 0 || !TryGetDate(out date)) return;

            DateTime dayStart = date.Date;
            DateTime dayEnd = dayStart.AddDays(1);
            var busy = new HashSet<DateTime>(_contextDB.Appointments
                .Where(x => x.ScheduledAt >= dayStart && x.ScheduledAt < dayEnd
                    && x.Status != AppointmentStatus.Cancelled
                    && (x.DoctorId == doctorId || x.PatientId == patientId))
                .Select(x => x.ScheduledAt).ToList());

            foreach (var time in GetAllowedTimes())
            {
                DateTime slot = date.Date.Add(time);
                if (slot <= Helper.Now || busy.Contains(slot)) continue;
                string value = time.ToString(@"hh\:mm", CultureInfo.InvariantCulture);
                ddlTime.Items.Add(new ListItem(value, value));
            }
        }

        // Tạo danh sách giờ khám sáng/chiều theo bước 30 phút.
        private static IEnumerable<TimeSpan> GetAllowedTimes()
        {
            for (var time = new TimeSpan(8, 0, 0); time <= new TimeSpan(11, 30, 0); time = time.Add(TimeSpan.FromMinutes(30)))
                yield return time;
            for (var time = new TimeSpan(13, 30, 0); time <= new TimeSpan(16, 30, 0); time = time.Add(TimeSpan.FromMinutes(30)))
                yield return time;
        }

        // Nạp lại giờ trống sau khi người dùng đổi ngày.
        protected void txtDate_TextChanged(object sender, EventArgs e)
        {
            BindAvailableTimes();
        }

        // Kiểm tra ngày giờ thuộc khung hợp lệ và nằm trong tương lai.
        protected void cvSlot_ServerValidate(object source, ServerValidateEventArgs args)
        {
            DateTime scheduledAt;
            args.IsValid = TryGetScheduledAt(out scheduledAt) && scheduledAt > Helper.Now && GetAllowedTimes().Contains(scheduledAt.TimeOfDay);
        }

        // Lưu lịch sau khi kiểm tra lại dữ liệu trên server và xử lý tranh chấp BR-21.
        protected void btnBook_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;

            DateTime scheduledAt;
            int doctorId = GetDoctorId();
            int patientId = GetPatientId();
            int serviceId;
            if (doctorId <= 0 || patientId <= 0 || !int.TryParse(ddlService.SelectedValue, out serviceId)
                || !TryGetScheduledAt(out scheduledAt) || scheduledAt <= Helper.Now || !GetAllowedTimes().Contains(scheduledAt.TimeOfDay))
            {
                lblMsg.CssClass = "text-danger d-block mb-3";
                lblMsg.Text = "Thông tin đặt lịch không hợp lệ. Vui lòng chọn lại.";
                BindAvailableTimes();
                return;
            }

            var doctor = _contextDB.Doctors.Include("Users").FirstOrDefault(x => x.DoctorId == doctorId && !x.Users.IsLocked);
            var service = _contextDB.Services.FirstOrDefault(x => x.ServiceId == serviceId && x.IsActive);
            if (doctor == null || service == null)
            {
                lblMsg.CssClass = "text-danger d-block mb-3";
                lblMsg.Text = "Bác sĩ hoặc dịch vụ hiện không còn khả dụng.";
                LoadDoctor();
                BindServices();
                BindAvailableTimes();
                return;
            }

            bool occupied = _contextDB.Appointments.Any(x => x.ScheduledAt == scheduledAt && x.Status != AppointmentStatus.Cancelled
                && (x.DoctorId == doctorId || x.PatientId == patientId));
            if (occupied)
            {
                lblMsg.CssClass = "text-danger d-block mb-3";
                lblMsg.Text = "Khung giờ vừa có người đặt hoặc bạn đã có lịch vào giờ này.";
                BindAvailableTimes();
                return;
            }

            var appointment = new Appointments
            {
                PatientId = patientId,
                DoctorId = doctorId,
                ServiceId = serviceId,
                ScheduledAt = scheduledAt,
                Status = AppointmentStatus.Pending,
                Notes = string.IsNullOrWhiteSpace(txtNotes.Text) ? null : txtNotes.Text.Trim()
            };
            _contextDB.Appointments.Add(appointment);

            try
            {
                _contextDB.SaveChanges();
                lblMsg.CssClass = "alert alert-success d-block mb-3";
                lblMsg.Text = "Đặt lịch thành công.";
                hplMyAppointments.Visible = true;
                btnBook.Enabled = false;
            }
            catch (DbUpdateException)
            {
                lblMsg.CssClass = "text-danger d-block mb-3";
                lblMsg.Text = "Khung giờ vừa có người đặt. Vui lòng chọn giờ khác.";
                _contextDB.Entry(appointment).State = System.Data.Entity.EntityState.Detached;
                BindAvailableTimes();
            }
            catch (Exception)
            {
                lblMsg.CssClass = "text-danger d-block mb-3";
                lblMsg.Text = "Không thể lưu lịch hẹn lúc này. Vui lòng thử lại.";
            }
        }

        // Lấy ngày từ ô nhập theo định dạng ISO của input date.
        private bool TryGetDate(out DateTime date)
        {
            return DateTime.TryParseExact(txtDate.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out date);
        }

        // Ghép ngày và giờ đã chọn thành thời điểm lịch hẹn.
        private bool TryGetScheduledAt(out DateTime scheduledAt)
        {
            scheduledAt = DateTime.MinValue;
            DateTime date;
            TimeSpan time;
            if (!TryGetDate(out date) || !TimeSpan.TryParseExact(ddlTime.SelectedValue, @"hh\:mm", CultureInfo.InvariantCulture, out time)) return false;
            scheduledAt = date.Date.Add(time);
            return true;
        }

        // Đọc mã bác sĩ đã xác thực từ QueryString đầu trang.
        private int GetDoctorId()
        {
            return ViewState["DoctorId"] is int ? (int)ViewState["DoctorId"] : 0;
        }

        // Tìm hồ sơ bệnh nhân gắn với tài khoản đăng nhập.
        private int GetPatientId()
        {
            if (!(Session["User"] is int)) return 0;
            int userId = (int)Session["User"];
            var patient = _contextDB.Patients.FirstOrDefault(x => x.UserId == userId);
            return patient == null ? 0 : patient.PatientId;
        }
    }
}
