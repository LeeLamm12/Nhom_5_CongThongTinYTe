using System;
using System.Web.UI;
using WebsiteYTe.Code;

namespace WebsiteYTe.UserControls
{
    public partial class UCStatusBadge : UserControl
    {
        public string Status { get; set; }

        // Render nhãn trạng thái sau khi giá trị bind từ trang cha đã có.
        protected override void OnPreRender(EventArgs e)
        {
            RenderBadge();
            base.OnPreRender(e);
        }

        // Chọn nội dung/màu theo hai nhóm trạng thái trong hệ thống.
        private void RenderBadge()
        {
            string text = Status ?? string.Empty;
            string cssClass;

            switch (text)
            {
                case AppointmentStatus.Pending:
                    text = "Chờ xác nhận";
                    cssClass = "badge bg-warning text-dark";
                    break;
                case AppointmentStatus.Confirmed:
                    text = "Đã xác nhận";
                    cssClass = "badge bg-primary";
                    break;
                case AppointmentStatus.Completed:
                    text = "Hoàn tất";
                    cssClass = "badge bg-success";
                    break;
                case AppointmentStatus.Cancelled:
                    text = "Đã hủy";
                    cssClass = "badge bg-secondary";
                    break;
                case ScanStatus.PendingReview:
                    text = "Chờ duyệt";
                    cssClass = "badge bg-warning text-dark";
                    break;
                case ScanStatus.Approved:
                    text = "Đã duyệt";
                    cssClass = "badge bg-success";
                    break;
                case ScanStatus.Rejected:
                    text = "Bị bác bỏ";
                    cssClass = "badge bg-danger";
                    break;
                default:
                    cssClass = "badge bg-light text-dark";
                    break;
            }

            litBadge.Text = "<span class=\"" + cssClass + "\">" + Server.HtmlEncode(text) + "</span>";
        }
    }
}
