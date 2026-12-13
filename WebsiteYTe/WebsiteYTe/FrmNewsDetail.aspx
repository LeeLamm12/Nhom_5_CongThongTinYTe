<%@ Page Title="Chi tiết tin" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmNewsDetail.aspx.cs" Inherits="WebsiteYTe.FrmNewsDetail" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<asp:Panel ID="pnlArticle" runat="server" Visible="false" CssClass="clinic-article">
    <span class="clinic-news-date"><asp:Label ID="lblPostedAt" runat="server" /></span>
    <h1><asp:Label ID="lblTitle" runat="server" /></h1>
    <p class="lead"><asp:Label ID="lblSummary" runat="server" /></p>
    <div class="clinic-article-body"><asp:Literal ID="litContent" runat="server" Mode="PassThrough" /></div>
</asp:Panel>
<asp:Panel ID="pnlNotFound" runat="server" Visible="false" CssClass="alert alert-info">
    <h1 class="h4">Không tìm thấy tin tức</h1>
    <a href="FrmNews.aspx">Quay lại tin tức</a>
</asp:Panel>
</asp:Content>