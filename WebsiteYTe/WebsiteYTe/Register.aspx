<%@ Page Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WebsiteYTe.Register" %>
<asp:Content ContentPlaceHolderID="MainContent" runat="server">
<div class="mx-auto" style="max-width:400px">
    <h3>Đăng ký bệnh nhân</h3>
    <asp:ValidationSummary runat="server" CssClass="text-danger" />
    <asp:TextBox ID="txtHoTen" runat="server" MaxLength="100" CssClass="form-control mb-2" placeholder="Họ tên" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen" ErrorMessage="Nhập họ tên" Display="None" />
    <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" CssClass="form-control mb-2" placeholder="Email" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Nhập email" Display="None" />
    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationExpression="^\s*[^@\s]+@[^@\s]+\.[^@\s]+\s*$" ErrorMessage="Email không hợp lệ" Display="None" />
    <asp:TextBox ID="txtMK" runat="server" TextMode="Password" CssClass="form-control mb-2" placeholder="Mật khẩu (từ 6 ký tự)" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMK" ErrorMessage="Nhập mật khẩu" Display="None" />
    <asp:RegularExpressionValidator runat="server" ControlToValidate="txtMK" ValidationExpression="^.{6,}$" ErrorMessage="Mật khẩu từ 6 ký tự" Display="None" />
    <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="form-control mb-2" placeholder="Nhập lại mật khẩu" />
    <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirm" ErrorMessage="Nhập lại mật khẩu" Display="None" />
    <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtMK" ErrorMessage="Mật khẩu nhập lại không khớp" Display="None" />
    <asp:Button ID="btnRegister" runat="server" Text="Đăng ký" CssClass="btn btn-primary" OnClick="btnRegister_Click" />
    <div><asp:Label ID="lblMsg" runat="server" CssClass="text-danger" /></div>
</div>
</asp:Content>
