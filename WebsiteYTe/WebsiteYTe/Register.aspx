<%@ Page Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WebsiteYTe.Register" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<div class="clinic-auth-card">
    <aside class="clinic-auth-aside">
        <div class="clinic-auth-brand">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
            Phòng khám Y tế
        </div>
        <h2>Tạo tài khoản bệnh nhân</h2>
        <p>Đăng ký để đặt lịch khám và xem thông tin bệnh án trực tuyến.</p>
        <ul class="clinic-auth-points">
            <li><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg>Chọn bác sĩ, dịch vụ và khung giờ phù hợp</li>
            <li><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg>Theo dõi lịch khám và bệnh án của bạn</li>
        </ul>
    </aside>
    <div class="clinic-auth-form">
        <h1 class="clinic-auth-title">Đăng ký bệnh nhân</h1>
        <p class="clinic-auth-sub">Điền thông tin bên dưới để tạo tài khoản.</p>
        <asp:ValidationSummary runat="server" CssClass="alert alert-danger" />

        <div class="clinic-field">
            <asp:Label runat="server" AssociatedControlID="txtHoTen" Text="Họ tên" CssClass="form-label" />
            <asp:TextBox ID="txtHoTen" runat="server" MaxLength="100" CssClass="form-control" placeholder="Nguyễn Văn A" autocomplete="name" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen" ErrorMessage="Nhập họ tên" Display="None" />
        </div>
        <div class="clinic-field">
            <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" CssClass="form-label" />
            <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" CssClass="form-control" placeholder="ten@email.com" autocomplete="email" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Nhập email" Display="None" />
            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationExpression="^\s*[^@\s]+@[^@\s]+\.[^@\s]+\s*$" ErrorMessage="Email không hợp lệ" Display="None" />
        </div>
        <div class="clinic-field">
            <asp:Label runat="server" AssociatedControlID="txtMK" Text="Mật khẩu" CssClass="form-label" />
            <asp:TextBox ID="txtMK" runat="server" TextMode="Password" CssClass="form-control" placeholder="Từ 6 ký tự" autocomplete="new-password" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMK" ErrorMessage="Nhập mật khẩu" Display="None" />
            <asp:RegularExpressionValidator runat="server" ControlToValidate="txtMK" ValidationExpression="^.{6,}$" ErrorMessage="Mật khẩu từ 6 ký tự" Display="None" />
        </div>
        <div class="clinic-field">
            <asp:Label runat="server" AssociatedControlID="txtConfirm" Text="Nhập lại mật khẩu" CssClass="form-label" />
            <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="form-control" placeholder="Nhập lại mật khẩu" autocomplete="new-password" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirm" ErrorMessage="Nhập lại mật khẩu" Display="None" />
            <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtMK" ErrorMessage="Mật khẩu nhập lại không khớp" Display="None" />
        </div>

        <div class="clinic-auth-actions">
            <asp:Button ID="btnRegister" runat="server" Text="Đăng ký" CssClass="btn btn-primary" OnClick="btnRegister_Click" />
            <span class="clinic-auth-alt">Đã có tài khoản? <a href="Login.aspx">Đăng nhập</a></span>
        </div>
        <div class="clinic-auth-message"><asp:Label ID="lblMsg" runat="server" CssClass="text-danger" /></div>
    </div>
</div>
</asp:Content>