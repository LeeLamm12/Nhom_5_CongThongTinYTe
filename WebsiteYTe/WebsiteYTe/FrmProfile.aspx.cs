using System;
using System.Globalization;
using System.Linq;
using System.Text.RegularExpressions;
using System.Data.Entity.Infrastructure;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
 public partial class FrmProfile : System.Web.UI.Page
 {
  private ClinicDB _contextDB = new ClinicDB();
  // Xác thực tài khoản và nạp hồ sơ lần đầu.
  protected void Page_Load(object sender, EventArgs e)
  {
   if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; }
   rvDateOfBirth.MaximumValue = Helper.Today.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture);
   if (!IsPostBack) { BindBloodTypes(); LoadProfile(); }
  }
  // Nạp các nhóm máu cho bệnh nhân.
  private void BindBloodTypes()
  {
   ddlBloodType.Items.Clear(); ddlBloodType.Items.Add(new ListItem("Chưa cập nhật", "")); string[] types = { "A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-" }; foreach (string type in types) ddlBloodType.Items.Add(new ListItem(type, type));
  }
  // Đưa thông tin người dùng và hồ sơ theo vai trò lên biểu mẫu.
  private void LoadProfile()
  {
   int userId = Convert.ToInt32(Session["User"]); var user = _contextDB.Users.FirstOrDefault(x => x.UserId == userId); if (user == null) { RedirectToLogin(); return; }
   lblEmail.Text = Server.HtmlEncode(user.Email); txtFullName.Text = user.FullName; pnlPatient.Visible = user.Role == Roles.Patient; pnlDoctor.Visible = user.Role == Roles.Doctor;
   if (user.Role == Roles.Patient)
   {
    var patient = _contextDB.Patients.FirstOrDefault(x => x.UserId == userId); if (patient != null) { txtDateOfBirth.Text = patient.DateOfBirth.HasValue ? patient.DateOfBirth.Value.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture) : ""; txtPhone.Text = patient.Phone; txtAddress.Text = patient.Address; if (!string.IsNullOrEmpty(patient.BloodType) && ddlBloodType.Items.FindByValue(patient.BloodType) != null) ddlBloodType.SelectedValue = patient.BloodType; }
   }
   else if (user.Role == Roles.Doctor) lblSpecialty.Text = Server.HtmlEncode(_contextDB.Doctors.Where(x => x.UserId == userId).Select(x => x.Specialty).FirstOrDefault() ?? "Chưa cập nhật");
  }
  // Lưu họ tên và các trường hồ sơ bệnh nhân sau khi kiểm tra phía máy chủ.
  protected void btnSaveProfile_Click(object sender, EventArgs e)
  {
   if (!Page.IsValid) return; int userId = Convert.ToInt32(Session["User"]); var user = _contextDB.Users.FirstOrDefault(x => x.UserId == userId); if (user == null) { RedirectToLogin(); return; }
   string fullName = txtFullName.Text.Trim(); if (fullName.Length == 0 || fullName.Length > 100) { ShowMessage("Họ tên không hợp lệ.", true); return; }
   DateTime dob = DateTime.MinValue; string phone = txtPhone.Text.Trim(); string address = txtAddress.Text.Trim();
   if (user.Role == Roles.Patient)
   {
    if (!string.IsNullOrWhiteSpace(txtDateOfBirth.Text) && (!DateTime.TryParseExact(txtDateOfBirth.Text, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out dob) || dob.Date < new DateTime(1900, 1, 1) || dob.Date > Helper.Today)) { ShowMessage("Ngày sinh phải từ năm 1900 đến hiện tại.", true); return; }
    if (phone.Length > 0 && !Regex.IsMatch(phone, "^0[0-9]{9}$")) { ShowMessage("Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0.", true); return; }
    if (address.Length > 200 || (ddlBloodType.SelectedValue.Length > 0 && ddlBloodType.Items.FindByValue(ddlBloodType.SelectedValue) == null)) { ShowMessage("Địa chỉ hoặc nhóm máu không hợp lệ.", true); return; }
   }
   try
   {
    user.FullName = fullName;
    if (user.Role == Roles.Patient)
    {
     var patient = _contextDB.Patients.FirstOrDefault(x => x.UserId == userId); if (patient == null) { patient = new Patient { UserId = userId }; _contextDB.Patients.Add(patient); }
     patient.DateOfBirth = string.IsNullOrWhiteSpace(txtDateOfBirth.Text) ? (DateTime?)null : dob.Date; patient.Phone = phone.Length == 0 ? null : phone; patient.Address = address.Length == 0 ? null : address; patient.BloodType = ddlBloodType.SelectedValue.Length == 0 ? null : ddlBloodType.SelectedValue;
    }
    _contextDB.SaveChanges(); Session["FullName"] = fullName; ShowMessage("Đã lưu hồ sơ.", false);
   }
   catch (DbUpdateException) { ShowMessage("Thông tin hồ sơ không hợp lệ hoặc vượt giới hạn dữ liệu.", true); }
   catch (Exception) { ShowMessage("Không thể lưu hồ sơ lúc này. Vui lòng thử lại.", true); }
  }
  // Đổi mật khẩu bằng salt mới sau khi xác minh mật khẩu hiện tại.
  protected void btnChangePassword_Click(object sender, EventArgs e)
  {
   if (!Page.IsValid) return; if (txtNewPassword.Text.Length < 8 || txtNewPassword.Text.Length > 100 || txtNewPassword.Text != txtConfirmPassword.Text) { ShowMessage("Mật khẩu mới không hợp lệ hoặc nhập lại chưa khớp.", true); return; }
   int userId = Convert.ToInt32(Session["User"]); var user = _contextDB.Users.FirstOrDefault(x => x.UserId == userId); if (user == null) { RedirectToLogin(); return; }
   if (!string.Equals(user.PasswordHash, Helper.Hash(user.PasswordSalt, txtCurrentPassword.Text), StringComparison.OrdinalIgnoreCase)) { ShowMessage("Mật khẩu hiện tại không chính xác.", true); return; }
   try { user.PasswordSalt = Guid.NewGuid().ToString(); user.PasswordHash = Helper.Hash(user.PasswordSalt, txtNewPassword.Text); _contextDB.SaveChanges(); txtCurrentPassword.Text = ""; txtNewPassword.Text = ""; txtConfirmPassword.Text = ""; ShowMessage("Đã đổi mật khẩu. Hãy dùng mật khẩu mới ở lần đăng nhập tiếp theo.", false); }
   catch (Exception) { ShowMessage("Không thể đổi mật khẩu lúc này. Vui lòng thử lại.", true); }
  }
  // Chuyển về đăng nhập nếu tài khoản trong session không còn hợp lệ.
  private void RedirectToLogin() { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); }
  // Hiển thị thông báo đã mã hóa.
  private void ShowMessage(string text, bool error) { lblMsg.CssClass = error ? "alert alert-danger d-block" : "alert alert-success d-block"; lblMsg.Text = Server.HtmlEncode(text); }
 }
}
