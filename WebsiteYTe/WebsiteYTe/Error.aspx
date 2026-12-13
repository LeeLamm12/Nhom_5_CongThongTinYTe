<%@ Page Title="" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="WebsiteYTe.Error" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="clinic-status-card">
        <div class="clinic-status-icon is-error"><svg width="28" height="28" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="10"/><path d="M12 8v4M12 16h.01"/></svg></div>
        <h1>Đã xảy ra lỗi</h1>
        <p>Hệ thống gặp sự cố, vui lòng thử lại sau.</p>
        <div class="clinic-status-actions"><a class="btn btn-primary" href="Default.aspx">Về trang chủ</a></div>
    </div>
</asp:Content>