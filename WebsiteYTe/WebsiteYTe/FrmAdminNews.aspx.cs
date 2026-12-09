using System;
using System.Linq;
using System.Web.UI.WebControls;
using WebsiteYTe.Code;
using WebsiteYTe.Models;
namespace WebsiteYTe
{
 public partial class FrmAdminNews : System.Web.UI.Page
 {
  private ClinicDB _contextDB = new ClinicDB();
  // Chặn vai trò khác quản trị và nạp tin theo bộ lọc.
  protected void Page_Load(object sender, EventArgs e) { if (Session["User"] == null) { Response.Redirect("~/Login.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; } if ((Session["Role"] as string) != Roles.Admin) { Response.Redirect("~/FrmAccessDenied.aspx", false); Context.ApplicationInstance.CompleteRequest(); return; } if (!IsPostBack) { ViewState["Search"] = ""; ViewState["SortDesc"] = true; } BindNews(); }
  // Tìm tin theo tiêu đề và sắp xếp ngày đăng mới nhất.
  private void BindNews() { string search = ViewState["Search"] as string ?? ""; var q = _contextDB.News.AsQueryable(); if (search.Length > 0) q = q.Where(x => x.Title.Contains(search)); q = (bool)ViewState["SortDesc"] ? q.OrderByDescending(x => x.PostedAt) : q.OrderBy(x => x.PostedAt); gvNews.DataSource = q.Select(x => new { x.NewsId, x.Title, x.PostedAt }).ToList(); gvNews.DataBind(); }
  // Lọc tiêu đề và quay lại trang đầu.
  protected void btnFilter_Click(object sender, EventArgs e) { ViewState["Search"] = txtSearch.Text.Trim(); gvNews.PageIndex = 0; BindNews(); }
  // Đổi chiều sắp xếp ngày đăng.
  protected void gvNews_Sorting(object sender, GridViewSortEventArgs e) { ViewState["SortDesc"] = !(bool)ViewState["SortDesc"]; BindNews(); }
  // Chuyển trang trong danh sách tin.
  protected void gvNews_PageIndexChanging(object sender, GridViewPageEventArgs e) { gvNews.PageIndex = e.NewPageIndex; BindNews(); }
  // Nạp nội dung để sửa hoặc xóa tin đã chọn.
  protected void gvNews_RowCommand(object sender, GridViewCommandEventArgs e) { int id; if (!int.TryParse(Convert.ToString(e.CommandArgument), out id)) return; var news = _contextDB.News.FirstOrDefault(x => x.NewsId == id); if (news == null) { ShowMessage("Không tìm thấy tin.", true); return; } if (e.CommandName == "EditNews") { hfNewsId.Value = id.ToString(); lblFormTitle.Text = "Sửa tin"; txtTitle.Text = news.Title; txtSummary.Text = news.Summary; txtContent.Text = news.Content; return; } if (e.CommandName == "DeleteNews") { try { _contextDB.News.Remove(news); _contextDB.SaveChanges(); ClearForm(); ShowMessage("Đã xóa tin.", false); BindNews(); } catch (Exception) { ShowMessage("Không thể xóa tin lúc này.", true); } } }
  // Tạo mới hoặc cập nhật văn bản tin tức.
  protected void btnSaveNews_Click(object sender, EventArgs e) { if (!Page.IsValid) return; string title = txtTitle.Text.Trim(), summary = txtSummary.Text.Trim(), content = txtContent.Text; if (title.Length == 0 || title.Length > 200 || summary.Length > 500 || content.Length == 0) { ShowMessage("Hãy nhập tiêu đề, tóm tắt và nội dung hợp lệ.", true); return; } int id; bool editing = int.TryParse(hfNewsId.Value, out id) && id > 0; try { var item = editing ? _contextDB.News.FirstOrDefault(x => x.NewsId == id) : new News(); if (item == null) { ShowMessage("Không tìm thấy tin.", true); return; } item.Title = title; item.Summary = summary; item.Content = content; if (!editing) { item.PostedAt = DateTime.Now; item.AuthorUserId = Convert.ToInt32(Session["User"]); _contextDB.News.Add(item); } _contextDB.SaveChanges(); ClearForm(); ShowMessage(editing ? "Đã cập nhật tin." : "Đã đăng tin.", false); BindNews(); } catch (Exception) { ShowMessage("Không thể lưu tin lúc này. Vui lòng thử lại.", true); } }
  // Xóa nội dung biểu mẫu tin.
  protected void btnClearNews_Click(object sender, EventArgs e) { ClearForm(); }
  private void ClearForm() { hfNewsId.Value = "0"; lblFormTitle.Text = "Thêm tin"; txtTitle.Text = ""; txtSummary.Text = ""; txtContent.Text = ""; }
  // Hiển thị thông báo không chứa lỗi kỹ thuật.
  private void ShowMessage(string text, bool error) { lblMsg.CssClass = error ? "alert alert-danger d-block" : "alert alert-success d-block"; lblMsg.Text = Server.HtmlEncode(text); }
 }
}
