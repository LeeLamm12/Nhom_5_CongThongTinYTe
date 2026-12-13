<%@ Page Title="" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAccessDenied.aspx.cs" Inherits="WebsiteYTe.FrmAccessDenied" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="clinic-status-card">
        <div class="clinic-status-icon is-warning"><svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg></div>
        <h1>Bạn không có quyền truy cập trang này</h1>
        <p>Hãy kiểm tra tài khoản hoặc đăng nhập bằng tài khoản phù hợp.</p>
        <div class="clinic-status-actions">
            <a class="btn btn-primary" href="Default.aspx">Về trang chủ</a>
            <a class="btn btn-outline-secondary" href="Login.aspx">Đăng nhập</a>
        </div>
    </div>
</asp:Content>