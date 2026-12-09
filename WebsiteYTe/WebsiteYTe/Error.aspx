<%@ Page Title="" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Error.aspx.cs" Inherits="WebsiteYTe.Error" %>

<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>

<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <div class="alert alert-danger"><h1 class="h4">Đã xảy ra lỗi</h1><p>Hệ thống gặp sự cố, vui lòng thử lại sau.</p><a class="alert-link" href="Default.aspx">Về trang chủ</a></div>
</asp:Content>
