using System;
using System.Globalization;
using System.Linq;
using System.Data.Entity;
using System.Data.Entity.Infrastructure;
using System.IO;
using System.Web;
using System.Web.UI.WebControls;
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
        private readonly IDiagnosisService _diagnosisService = new MockDiagnosisService();
        private const int MaxImageBytes = 10 * 1024 * 1024;
        private const string XrayFolder = "~/Uploads/xray/";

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
            BindScans();
            if (!IsPostBack) PopulateRecordFields();
            if (!IsPostBack && Request.QueryString["toolarge"] == "1")
                ShowMessage("Ảnh quá lớn. Chỉ nhận ảnh JPG hoặc PNG tối đa 10 MB.", true);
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
            pnlUpload.Visible = canEdit && _record != null;
            pnlScans.Visible = _record != null;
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

        // Nạp các lượt chẩn đoán thuộc bệnh án hiện tại.
        private void BindScans()
        {
            if (_record == null)
            {
                gvScans.DataSource = null;
                gvScans.DataBind();
                pnlReview.Visible = false;
                return;
            }
            gvScans.DataSource = _contextDB.DiagnosticScans.Where(x => x.RecordId == _record.RecordId).OrderByDescending(x => x.ScannedAt).ToList();
            gvScans.DataBind();
            if (_appointment.Status != AppointmentStatus.Confirmed || _record.IsLocked)
                pnlReview.Visible = false;
        }

        // Kiểm tra lại quyền sở hữu và trạng thái trước mỗi thao tác với ảnh.
        private bool CanManageScans()
        {
            return LoadPageContext() && _appointment.Status == AppointmentStatus.Confirmed && _record != null && !_record.IsLocked;
        }

        // Kiểm tra đuôi, MIME, kích thước và chữ ký ảnh ở phía máy chủ.
        private bool ValidateUploadedImage(out string extension)
        {
            extension = null;
            if (!fuImage.HasFile)
            {
                ShowMessage("Bạn hãy chọn ảnh cần tải lên.", true);
                return false;
            }
            string postedExtension = Path.GetExtension(fuImage.FileName);
            if (string.Equals(postedExtension, ".jpg", StringComparison.OrdinalIgnoreCase) || string.Equals(postedExtension, ".jpeg", StringComparison.OrdinalIgnoreCase))
                extension = ".jpg";
            else if (string.Equals(postedExtension, ".png", StringComparison.OrdinalIgnoreCase))
                extension = ".png";
            else
            {
                ShowMessage("Chỉ chấp nhận ảnh JPG hoặc PNG.", true);
                return false;
            }
            string mime = (fuImage.PostedFile.ContentType ?? string.Empty).ToLowerInvariant();
            if ((extension == ".png" && mime != "image/png") || (extension == ".jpg" && mime != "image/jpeg"))
            {
                ShowMessage("Định dạng ảnh và loại nội dung không khớp.", true);
                return false;
            }
            if (fuImage.PostedFile.ContentLength <= 0 || fuImage.PostedFile.ContentLength > MaxImageBytes)
            {
                ShowMessage("Ảnh phải có dung lượng tối đa 10 MB.", true);
                return false;
            }
            byte[] signature = new byte[8];
            Stream stream = fuImage.PostedFile.InputStream;
            stream.Position = 0;
            int count = stream.Read(signature, 0, signature.Length);
            stream.Position = 0;
            bool isPng = count >= 4 && signature[0] == 0x89 && signature[1] == 0x50 && signature[2] == 0x4E && signature[3] == 0x47;
            bool isJpeg = count >= 3 && signature[0] == 0xFF && signature[1] == 0xD8 && signature[2] == 0xFF;
            if ((extension == ".png" && !isPng) || (extension == ".jpg" && !isJpeg))
            {
                ShowMessage("Nội dung file không phải ảnh đúng định dạng đã chọn.", true);
                return false;
            }
            return true;
        }

        // Lưu ảnh bằng tên ngẫu nhiên, chưa tạo lượt chẩn đoán.
        protected void btnUploadImage_Click(object sender, EventArgs e)
        {
            if (!CanManageScans())
            {
                ShowMessage("Lịch này không còn cho phép tải ảnh.", true);
                return;
            }
            string extension;
            if (!ValidateUploadedImage(out extension)) return;
            string relativePath = XrayFolder + Guid.NewGuid().ToString("N") + extension;
            string physicalPath = Server.MapPath(relativePath);
            try
            {
                string directory = Path.GetDirectoryName(physicalPath);
                if (!Directory.Exists(directory)) Directory.CreateDirectory(directory);
                fuImage.SaveAs(physicalPath);
                ViewState["PendingImagePath"] = relativePath;
                imgPreview.ImageUrl = relativePath;
                pnlPreview.Visible = true;
                BindScans();
                ShowMessage("Đã tải ảnh. Hãy xem trước rồi chọn Phân tích AI.", false);
            }
            catch (Exception)
            {
                ShowMessage("Không thể lưu ảnh lúc này. Vui lòng thử lại.", true);
            }
        }

        // Phân tích ảnh đã lưu và tạo một lượt chờ bác sĩ duyệt.
        protected void btnAnalyze_Click(object sender, EventArgs e)
        {
            if (!CanManageScans())
            {
                ShowMessage("Bệnh án không còn cho phép phân tích ảnh.", true);
                return;
            }
            string relativePath = ViewState["PendingImagePath"] as string;
            string physicalPath;
            if (!TryGetSafeImagePath(relativePath, out physicalPath) || !File.Exists(physicalPath))
            {
                ShowMessage("Không tìm thấy ảnh xem trước. Hãy tải ảnh lại.", true);
                return;
            }
            try
            {
                byte[] image = File.ReadAllBytes(physicalPath);
                AiResult result = _diagnosisService.Analyze(image);
                if (result == null || string.IsNullOrWhiteSpace(result.Label) || result.Confidence < 0 || result.Confidence > 1)
                {
                    ShowMessage("Dịch vụ phân tích chưa trả về kết quả hợp lệ.", true);
                    return;
                }
                _contextDB.DiagnosticScans.Add(new DiagnosticScans
                {
                    RecordId = _record.RecordId,
                    ImagePath = relativePath,
                    AiLabel = result.Label.Length > 100 ? result.Label.Substring(0, 100) : result.Label,
                    Confidence = result.Confidence,
                    Status = ScanStatus.PendingReview,
                    ScannedAt = Helper.Now
                });
                _contextDB.SaveChanges();
                ViewState.Remove("PendingImagePath");
                pnlPreview.Visible = false;
                BindScans();
                ShowMessage("Đã phân tích ảnh. Lượt chẩn đoán đang chờ bác sĩ duyệt.", false);
            }
            catch (Exception)
            {
                ShowMessage("Không thể phân tích hoặc lưu kết quả lúc này. Vui lòng thử lại.", true);
            }
        }

        // Chọn lượt chờ duyệt sau khi nạp lại dữ liệu theo quyền sở hữu.
        protected void gvScans_RowCommand(object sender, GridViewCommandEventArgs e)
        {
            if (!CanManageScans())
            {
                ShowMessage("Bệnh án không còn cho phép thao tác.", true);
                return;
            }
            int scanId;
            if (!int.TryParse(Convert.ToString(e.CommandArgument, CultureInfo.InvariantCulture), out scanId)) return;
            DiagnosticScans scan = FindOwnedScan(scanId);
            if (scan == null)
            {
                ShowMessage("Không tìm thấy lượt chẩn đoán.", true);
                return;
            }
            if (e.CommandName == "SelectScan")
            {
                if (scan.Status != ScanStatus.PendingReview)
                {
                    ShowMessage("Chỉ lượt đang chờ duyệt mới có thể được xử lý.", true);
                    return;
                }
                ViewState["SelectedScanId"] = scan.ScanId;
                lblSelectedScan.Text = scan.ScanId.ToString(CultureInfo.InvariantCulture);
                pnlReview.Visible = true;
                BindScans();
            }
            else if (e.CommandName == "DeleteScan") DeleteScan(scan);
        }

        // Ẩn các thao tác không còn hợp lệ khi bệnh án chỉ đọc hoặc đã duyệt.
        protected void gvScans_RowDataBound(object sender, GridViewRowEventArgs e)
        {
            if (e.Row.RowType != DataControlRowType.DataRow) return;
            DiagnosticScans scan = e.Row.DataItem as DiagnosticScans;
            bool canEdit = _appointment.Status == AppointmentStatus.Confirmed && _record != null && !_record.IsLocked;
            LinkButton select = e.Row.FindControl("btnSelectScan") as LinkButton;
            LinkButton delete = e.Row.FindControl("btnDeleteScan") as LinkButton;
            if (select != null) select.Visible = canEdit && scan != null && scan.Status == ScanStatus.PendingReview;
            if (delete != null) delete.Visible = canEdit && scan != null && scan.Status != ScanStatus.Approved;
        }

        // Duyệt một lượt còn chờ, bắt buộc có kết luận bác sĩ.
        protected void btnApprove_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            ProcessReview(ScanStatus.Approved, txtConclusion.Text.Trim());
        }

        // Bác bỏ một lượt còn chờ, bắt buộc có lý do.
        protected void btnReject_Click(object sender, EventArgs e)
        {
            if (!Page.IsValid) return;
            ProcessReview(ScanStatus.Rejected, txtRejectReason.Text.Trim());
        }

        // Lưu quyết định cuối cùng cho lượt thuộc bệnh án hiện tại.
        private void ProcessReview(string status, string note)
        {
            if (!CanManageScans())
            {
                ShowMessage("Bệnh án không còn cho phép duyệt ảnh.", true);
                return;
            }
            int scanId;
            if (ViewState["SelectedScanId"] == null || !int.TryParse(Convert.ToString(ViewState["SelectedScanId"], CultureInfo.InvariantCulture), out scanId))
            {
                ShowMessage("Hãy chọn một lượt chẩn đoán.", true);
                return;
            }
            DiagnosticScans scan = FindOwnedScan(scanId);
            if (scan == null || scan.Status != ScanStatus.PendingReview)
            {
                ShowMessage("Lượt này không còn ở trạng thái chờ duyệt.", true);
                return;
            }
            try
            {
                scan.Status = status;
                scan.ReviewedAt = Helper.Now;
                if (status == ScanStatus.Approved) scan.DoctorConclusion = note.Length > 1000 ? note.Substring(0, 1000) : note;
                else scan.RejectReason = note.Length > 500 ? note.Substring(0, 500) : note;
                _contextDB.SaveChanges();
                ViewState.Remove("SelectedScanId");
                pnlReview.Visible = false;
                BindScans();
                ShowMessage(status == ScanStatus.Approved ? "Đã duyệt kết quả." : "Đã bác bỏ kết quả.", false);
            }
            catch (Exception)
            {
                ShowMessage("Không thể lưu quyết định lúc này. Vui lòng thử lại.", true);
            }
        }

        // Chỉ hiển thị ảnh trong thư mục X-quang hoặc ảnh mẫu của ứng dụng.
        protected string SafeScanPath(object pathValue)
        {
            return Helper.SafeScanPath(Convert.ToString(pathValue));
        }

        // Xóa lượt chưa duyệt và file ảnh tải lên trong thư mục x-ray (giữ nguyên file ảnh mẫu).
        private void DeleteScan(DiagnosticScans scan)
        {
            if (scan.Status == ScanStatus.Approved)
            {
                ShowMessage("Không thể xóa lượt đã được duyệt.", true);
                return;
            }
            bool isSample = Helper.IsSampleScanPath(scan.ImagePath);
            string physicalPath = null;
            if (!isSample && !TryGetSafeImagePath(scan.ImagePath, out physicalPath))
            {
                ShowMessage("Đường dẫn ảnh không hợp lệ; không thể xóa.", true);
                return;
            }
            try
            {
                if (!isSample && File.Exists(physicalPath)) File.Delete(physicalPath);
                _contextDB.DiagnosticScans.Remove(scan);
                _contextDB.SaveChanges();
                BindScans();
                ShowMessage(isSample ? "Đã xóa lượt chẩn đoán." : "Đã xóa lượt chẩn đoán và ảnh liên quan.", false);
            }
            catch (Exception)
            {
                ShowMessage("Không thể xóa lượt chẩn đoán lúc này. Vui lòng thử lại.", true);
            }
        }

        // Chỉ lấy lượt chẩn đoán thuộc bệnh án của lịch đang mở.
        private DiagnosticScans FindOwnedScan(int scanId)
        {
            return _contextDB.DiagnosticScans.FirstOrDefault(x => x.ScanId == scanId && x.RecordId == _record.RecordId);
        }

        // Chặn đường dẫn tuyệt đối và path traversal ra ngoài thư mục ảnh.
        private bool TryGetSafeImagePath(string relativePath, out string physicalPath)
        {
            physicalPath = null;
            if (string.IsNullOrWhiteSpace(relativePath) || !relativePath.StartsWith(XrayFolder, StringComparison.OrdinalIgnoreCase)) return false;
            try
            {
                string root = Path.GetFullPath(Server.MapPath(XrayFolder));
                string candidate = Path.GetFullPath(Server.MapPath(relativePath));
                if (!candidate.StartsWith(root.TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase)) return false;
                physicalPath = candidate;
                return true;
            }
            catch (Exception)
            {
                return false;
            }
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
                    CreatedAt = Helper.Now,
                    IsLocked = false
                };
                _contextDB.MedicalRecords.Add(_record);
            }
            _record.DiagnosisNotes = txtDiagnosisNotes.Text.Trim();
            _record.Prescription = string.IsNullOrWhiteSpace(txtPrescription.Text) ? null : txtPrescription.Text.Trim();
            if (!isNew) _record.UpdatedAt = Helper.Now;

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
