using System;
using System.Globalization;
using System.Linq;
using System.Data.Entity.Infrastructure;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
 public partial class FrmAdminServices : System.Web.UI.Page
 {
  private ClinicDB _contextDB = new ClinicDB();
  // Kiểm tra quyền quản trị và khởi tạo bộ lọc dịch vụ.
  protected void Page_Load(object sender, EventArgs e) { if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; } if ((Session["Role"] as string) != Roles.Admin) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; } if (!IsPostBack) { ddlActive.Items.Add(new ListItem("Mọi dịch vụ", "")); ddlActive.Items.Add(new ListItem("Đang hiện", "true")); ddlActive.Items.Add(new ListItem("Đang ẩn", "false")); ViewState["Search"] = ""; ViewState["Active"] = ""; ViewState["SortDesc"] = false; } BindServices(); }
  // Lọc và sắp xếp dịch vụ theo giá.
  private void BindServices() { string search = ViewState["Search"] as string ?? "", active = ViewState["Active"] as string ?? ""; var q = _contextDB.Services.AsQueryable(); if (search.Length > 0) q = q.Where(x => x.Name.Contains(search)); if (active.Length > 0) { bool value = active == "true"; q = q.Where(x => x.IsActive == value); } q = (ViewState["SortDesc"] != null && (bool)ViewState["SortDesc"]) ? q.OrderByDescending(x => x.Price) : q.OrderBy(x => x.Price); gvServices.DataSource = q.Select(x => new { x.ServiceId, x.Name, x.Description, x.Price, x.IsActive }).ToList(); gvServices.DataBind(); }
  // Áp dụng từ khóa và bộ lọc hiện/ẩn.
  protected void btnFilter_Click(object sender, EventArgs e) { ViewState["Search"] = txtSearch.Text.Trim(); ViewState["Active"] = ddlActive.SelectedValue; gvServices.PageIndex = 0; BindServices(); }
  // Đổi chiều sắp xếp theo giá.
  protected void gvServices_Sorting(object sender, GridViewSortEventArgs e) { ViewState["SortDesc"] = !(bool)ViewState["SortDesc"]; BindServices(); }
  // Chọn trang kế tiếp.
  protected void gvServices_PageIndexChanging(object sender, GridViewPageEventArgs e) { gvServices.PageIndex = e.NewPageIndex; BindServices(); }
  // Sửa, ẩn/hiện hoặc xóa dịch vụ theo mã từ lưới.
  protected void gvServices_RowCommand(object sender, GridViewCommandEventArgs e) { int id; if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return; var service = _contextDB.Services.FirstOrDefault(x => x.ServiceId == id); if (service == null) { ShowMessage("Không tìm thấy dịch vụ.", true); return; } if (e.CommandName == "EditService") { hfServiceId.Value = id.ToString(); txtName.Text = service.Name; txtDescription.Text = service.Description; txtPrice.Text = service.Price.ToString("0", CultureInfo.InvariantCulture); lblFormTitle.Text = "Sửa dịch vụ"; return; } if (e.CommandName == "ToggleService") { try { service.IsActive = !service.IsActive; _contextDB.SaveChanges(); ShowMessage(service.IsActive ? "Đã hiện dịch vụ." : "Đã ẩn dịch vụ.", false); } catch (Exception) { ShowMessage("Không thể đổi trạng thái dịch vụ.", true); } } else if (e.CommandName == "DeleteService") { if (_contextDB.Appointments.Any(x => x.ServiceId == id)) { ShowMessage("Dịch vụ đã có lịch hẹn; hãy ẩn thay vì xóa.", true); return; } try { _contextDB.Services.Remove(service); _contextDB.SaveChanges(); ClearForm(); ShowMessage("Đã xóa dịch vụ.", false); } catch (Exception) { ShowMessage("Không thể xóa dịch vụ lúc này.", true); } } BindServices(); }
  // Tạo hoặc sửa, kiểm tra tên duy nhất và giá không âm.
  protected void btnSaveService_Click(object sender, EventArgs e) { if (!Page.IsValid) return; string name = txtName.Text.Trim(), description = txtDescription.Text.Trim(); decimal price; if (name.Length == 0 || name.Length > 150 || description.Length > 1000 || !decimal.TryParse(txtPrice.Text, NumberStyles.Number, CultureInfo.InvariantCulture, out price) || price < 0 || price > 999999999999m) { ShowMessage("Hãy nhập tên, mô tả và giá hợp lệ.", true); return; } int id; bool editing = int.TryParse(hfServiceId.Value, out id) && id > 0; if (_contextDB.Services.Any(x => x.Name.ToLower() == name.ToLower() && (!editing || x.ServiceId != id))) { ShowMessage("Tên dịch vụ đã tồn tại.", true); return; } try { var service = editing ? _contextDB.Services.FirstOrDefault(x => x.ServiceId == id) : new Services { IsActive = true }; if (service == null) { ShowMessage("Không tìm thấy dịch vụ.", true); return; } service.Name = name; service.Description = description; service.Price = price; if (!editing) _contextDB.Services.Add(service); _contextDB.SaveChanges(); ClearForm(); ShowMessage(editing ? "Đã cập nhật dịch vụ." : "Đã thêm dịch vụ.", false); BindServices(); } catch (DbUpdateException) { ShowMessage("Tên dịch vụ đã tồn tại hoặc dữ liệu không hợp lệ.", true); } catch (Exception) { ShowMessage("Không thể lưu dịch vụ lúc này.", true); } }
  // Xóa bộ nhập dịch vụ.
  protected void btnClearService_Click(object sender, EventArgs e) { ClearForm(); }
  private void ClearForm() { hfServiceId.Value = "0"; lblFormTitle.Text = "Thêm dịch vụ"; txtName.Text = ""; txtDescription.Text = ""; txtPrice.Text = ""; }
  // Hiển thị thông báo an toàn.
  private void ShowMessage(string text, bool error) { lblMsg.CssClass = error ? "alert alert-danger d-block" : "alert alert-success d-block"; lblMsg.Text = Server.HtmlEncode(text); }
 }
}
