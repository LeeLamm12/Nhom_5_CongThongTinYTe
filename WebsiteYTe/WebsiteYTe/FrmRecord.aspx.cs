using System;
using System.Globalization;
using System.Linq;
using System.Data.Entity;
using System.Data.Entity.Infrastructure;
using WebsiteYTe.Code;
using WebsiteYTe.Models;

namespace WebsiteYTe
{
    public partial class FrmRecord : System.Web.UI.Page
    {
        private ClinicDB _contextDB = new ClinicDB();
        private Appointments _appointment;
        private MedicalRecords _record;
        private int _doctorId;

        // Kiểm tra vai trò/sở hữu mỗi request và nạp dữ liệu lần đầu.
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
            if (!LoadPageContext())
            {
                ShowNotFound();
                return;
            }

            pnlRecord.Visible = true;
            PopulateAppointmentInfo();
            SetRecordPanels();
            BindOlderRecords();
            if (!IsPostBack) PopulateRecordFields();
        }

        // Tải lịch chỉ khi lịch đó thuộc bác sĩ đăng nhập.
        private bool LoadPageContext()
        {
            int appointmentId;
            if (!(Session["User"] is int) || !int.TryParse(Request.QueryString["appointmentId"], out appointmentId) || appointmentId <= 0)
                return false;

            int userId = (int)Session["User"];
            _doctorId = _contextDB.Doctors.Where(x => x.UserId == userId).Select(x => x.DoctorId).FirstOrDefault();
            if (_doctorId <= 0) return false;

            _appointment = _contextDB.Appointments
                .Include("Patients.User")
                .Include("Doctors.Users")
                .FirstOrDefault(x => x.AppointmentId == appointmentId && x.DoctorId == _doctorId);
            if (_appointment == null) return false;
            _record = _contextDB.MedicalRecords.FirstOrDefault(x => x.AppointmentId == appointmentId);
            return true;
        }

        // Hiện thông tin bệnh nhân/lịch bằng nội dung đã mã hóa.
        private void PopulateAppointmentInfo()
        {
            var patient = _appointment.Patients;
            lblPatientName.Text = Server.HtmlEncode(patient.User.FullName);
            lblDateOfBirth.Text = patient.DateOfBirth.HasValue ? Server.HtmlEncode(patient.DateOfBirth.Value.ToString("dd/MM/yyyy", CultureInfo.GetCultureInfo("vi-VN"))) : "Chưa cập nhật";
            lblBloodType.Text = Server.HtmlEncode(string.IsNullOrWhiteSpace(patient.BloodType) ? "Chưa cập nhật" : patient.BloodType);
            lblDoctorName.Text = Server.HtmlEncode(_appointment.Doctors.Users.FullName);
            lblScheduledAt.Text = Server.HtmlEncode(_appointment.ScheduledAt.ToString("dd/MM/yyyy HH:mm", CultureInfo.GetCultureInfo("vi-VN")));
            lblAppointmentStatus.Text = Server.HtmlEncode(_appointment.Status);
        }

        // Chọn form chỉnh sửa, chế độ chỉ đọc hoặc thông báo chưa đủ điều kiện.
        private void SetRecordPanels()
        {
            bool canEdit = _appointment.Status == AppointmentStatus.Confirmed && (_record == null || !_record.IsLocked);
            bool locked = _record != null && (_record.IsLocked || _appointment.Status == AppointmentStatus.Completed || _appointment.Status != AppointmentStatus.Confirmed);
            pnlRecordForm.Visible = canEdit;
            pnlReadOnly.Visible = locked;
            pnlUnavailable.Visible = _record == null && !canEdit;
            btnSaveRecord.Enabled = canEdit;
            if (locked)
            {
                lblDiagnosisReadOnly.Text = Server.HtmlEncode(_record.DiagnosisNotes ?? string.Empty);
                lblPrescriptionReadOnly.Text = Server.HtmlEncode(_record.Prescription ?? string.Empty);
            }
        }

        // Điền bệnh án hiện có vào biểu mẫu khi mở trang.
        private void PopulateRecordFields()
        {
            if (_record == null) return;
            txtDiagnosisNotes.Text = _record.DiagnosisNotes;
            txtPrescription.Text = _record.Prescription;
        }

        // Nạp các bệnh án cũ của cùng bệnh nhân và bác sĩ, loại bệnh án hiện tại.
        private void BindOlderRecords()
        {
            int patientId = _appointment.Patients.PatientId;
            int currentRecordId = _record == null ? 0 : _record.RecordId;
            var history = _contextDB.MedicalRecords
                .Where(x => x.RecordId != currentRecordId && x.Appointments.PatientId == patientId && x.Appointments.DoctorId == _doctorId)
                .OrderByDescending(x => x.CreatedAt)
                .Select(x => new { ScheduledAt = x.Appointments.ScheduledAt, x.CreatedAt, x.DiagnosisNotes, x.Prescription })
                .ToList();
            rptHistory.DataSource = history;
            rptHistory.DataBind();
            lblNoHistory.Visible = history.Count == 0;
        }

        // Tạo hoặc cập nhật bệnh án khi form hợp lệ và lịch còn được phép sửa.
        protected void btnSaveRecord_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            if (!LoadPageContext() || _appointment.Status != AppointmentStatus.Confirmed || (_record != null && _record.IsLocked))
            {
                ShowMessage("Lịch không còn cho phép tạo hoặc sửa bệnh án.", true);
                return;
            }

            bool isNew = _record == null;
            if (isNew)
            {
                _record = new MedicalRecords
                {
                    AppointmentId = _appointment.AppointmentId,
                    CreatedAt = DateTime.Now,
                    IsLocked = false
                };
                _contextDB.MedicalRecords.Add(_record);
            }
            _record.DiagnosisNotes = txtDiagnosisNotes.Text.Trim();
            _record.Prescription = string.IsNullOrWhiteSpace(txtPrescription.Text) ? null : txtPrescription.Text.Trim();
            if (!isNew) _record.UpdatedAt = DateTime.Now;

            try
            {
                _contextDB.SaveChanges();
                ShowMessage("Đã lưu bệnh án.", false);
                SetRecordPanels();
                BindOlderRecords();
            }
            catch (DbUpdateException)
            {
                ShowMessage("Không thể lưu bệnh án. Lịch này có thể đã có bệnh án.", true);
            }
            catch (Exception)
            {
                ShowMessage("Không thể lưu bệnh án lúc này. Vui lòng thử lại.", true);
            }
        }

        // Hiển thị thông báo đã mã hóa, không lộ chi tiết ngoại lệ.
        private void ShowMessage(string message, bool isError)
        {
            lblMsg.CssClass = isError ? "alert alert-danger d-block" : "alert alert-success d-block";
            lblMsg.Text = Server.HtmlEncode(message);
        }

        // Ẩn trang khi lịch không thuộc bác sĩ hoặc không tồn tại.
        private void ShowNotFound()
        {
            pnlRecord.Visible = false;
            pnlNotFound.Visible = true;
            lblNotFound.Text = Server.HtmlEncode("Không tìm thấy lịch hẹn.");
        }
    }
}
