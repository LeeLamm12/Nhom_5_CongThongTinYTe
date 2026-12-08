<%@ Page Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Login.aspx.cs" Inherits="WebsiteYTe.Login" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<div class="mx-auto" style="max-width:400px">
    <h3>Đăng nhập</h3>
    <asp:TextBox ID="txtEmail" runat="server" CssClass="form-control mb-2" placeholder="Email" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Nhập email" CssClass="text-danger" Display="Dynamic" />
    <asp:TextBox ID="txtMK" runat="server" TextMode="Password" CssClass="form-control mb-2" placeholder="Mật khẩu" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMK" ErrorMessage="Nhập mật khẩu" CssClass="text-danger" Display="Dynamic" />
    <div><asp:CheckBox ID="chkRemember" runat="server" Text=" Ghi nhớ email" /></div>
    <asp:Button ID="btnLogin" runat="server" Text="Đăng nhập" CssClass="btn btn-primary my-2" OnClick="btnLogin_Click" />
    <a href="Register.aspx">Đăng ký</a>
    <div><asp:Label ID="lblMsg" runat="server" CssClass="text-danger" /></div>
</div>
</asp:Content>
