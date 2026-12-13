<%@ Page Title="Dịch vụ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmServices.aspx.cs" Inherits="WebsiteYTe.FrmServices" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Dịch vụ phòng khám</h1>
<asp:Label ID="lblEmpty" runat="server" Visible="false" Text="Hiện chưa có dịch vụ được công bố." CssClass="clinic-empty" />
<asp:Repeater ID="rptServices" runat="server">
    <HeaderTemplate><div class="clinic-service-grid"></HeaderTemplate>
    <ItemTemplate>
        <article class="card clinic-service">
            <h2><%#: Eval("Name") %></h2>
            <p><%#: Eval("Description") %></p>
            <div class="clinic-price"><%#: Eval("Price", "{0:N0}") %> ₫</div>
        </article>
    </ItemTemplate>
    <FooterTemplate></div></FooterTemplate>
</asp:Repeater>
</asp:Content>