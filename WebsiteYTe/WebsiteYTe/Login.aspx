<%@ Page Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WebsiteYTe.Login" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<div class="clinic-auth-card">
    <aside class="clinic-auth-aside">
        <div class="clinic-auth-brand">
            <svg width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" aria-hidden="true"><path d="M12 5v14M5 12h14"/></svg>
            Phòng khám Y tế
        </div>
        <h2>Chào mừng quay lại</h2>
        <p>Đăng nhập để quản lý lịch khám và hồ sơ của bạn.</p>
        <ul class="clinic-auth-points">
            <li><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg>Đặt lịch với bác sĩ và dịch vụ phù hợp</li>
            <li><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg>Theo dõi trạng thái lịch khám</li>
            <li><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg>Phân quyền theo vai trò: bệnh nhân, bác sĩ, quản trị</li>
        </ul>
    </aside>
    <div class="clinic-auth-form">
        <h1 class="clinic-auth-title">Đăng nhập</h1>
        <p class="clinic-auth-sub">Nhập email và mật khẩu để tiếp tục.</p>

        <div class="clinic-field">
            <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" CssClass="form-label" />
            <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control" placeholder="ten@email.com" autocomplete="username" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Nhập email" CssClass="text-danger" Display="Dynamic" />
        </div>
        <div class="clinic-field">
            <asp:Label runat="server" AssociatedControlID="txtMK" Text="Mật khẩu" CssClass="form-label" />
            <asp:TextBox ID="txtMK" runat="server" TextMode="Password" CssClass="form-control" placeholder="Nhập mật khẩu" autocomplete="current-password" />
            <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMK" ErrorMessage="Nhập mật khẩu" CssClass="text-danger" Display="Dynamic" />
        </div>
        <asp:CheckBox ID="chkRemember" runat="server" Text="Ghi nhớ email" CssClass="clinic-check" />

        <div class="clinic-auth-actions">
            <asp:Button ID="btnLogin" runat="server" Text="Đăng nhập" CssClass="btn btn-primary" OnClick="btnLogin_Click" />
            <span class="clinic-auth-alt">Chưa có tài khoản? <a href="Register.aspx">Đăng ký</a></span>
        </div>
        <div class="clinic-auth-message"><asp:Label ID="lblMsg" runat="server" CssClass="text-danger" /></div>
    </div>
</div>
</asp:Content>