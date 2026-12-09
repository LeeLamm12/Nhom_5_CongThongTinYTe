<%@ Page Title="" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAccessDenied.aspx.cs" Inherits="WebsiteYTe.FrmAccessDenied" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="alert alert-warning"><h1 class="h4">Bạn không có quyền truy cập trang này</h1><p>Hãy kiểm tra tài khoản hoặc đăng nhập bằng tài khoản phù hợp.</p><a class="alert-link me-3" href="Default.aspx">Về trang chủ</a><a href="Login.aspx">Đăng nhập</a></div>
</asp:Content>
