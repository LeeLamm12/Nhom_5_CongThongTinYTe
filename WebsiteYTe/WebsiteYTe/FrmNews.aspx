<%@ Page Title="Tin tức" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmNews.aspx.cs" Inherits="WebsiteYTe.FrmNews" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Tin tức</h1>
<div class="input-group clinic-search">
    <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="150" placeholder="Tìm tiêu đề" />
    <asp:Button ID="btnSearch" runat="server" Text="Tìm" CssClass="btn btn-primary" OnClick="btnSearch_Click" />
</div>
<asp:ListView ID="lsvNews" runat="server" OnPagePropertiesChanging="dpNews_PagePropertiesChanging">
    <LayoutTemplate><div class="clinic-news-list"><asp:PlaceHolder ID="itemPlaceholder" runat="server" /></div></LayoutTemplate>
    <ItemTemplate>
        <article class="card clinic-news-item">
            <small class="clinic-news-date"><%#: Eval("PostedAt", "{0:dd/MM/yyyy HH:mm}") %></small>
            <h2><a href='<%# "FrmNewsDetail.aspx?id=" + Eval("NewsId") %>'><%#: Eval("Title") %></a></h2>
            <p><%#: Eval("Summary") %></p>
        </article>
    </ItemTemplate>
    <EmptyDataTemplate><p class="clinic-empty">Chưa có tin phù hợp.</p></EmptyDataTemplate>
</asp:ListView>
<div class="clinic-pager">
    <div class="clinic-pager">
    <asp:DataPager ID="dpNews" runat="server" PagedControlID="lsvNews" PageSize="5">
        <Fields><asp:NumericPagerField ButtonCount="7" /></Fields>
    </asp:DataPager>
</div>
</asp:Content>