<%@ Page Title="Hồ sơ cá nhân" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmProfile.aspx.cs" Inherits="WebsiteYTe.FrmProfile" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Hồ sơ cá nhân</h1>
<asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

<section class="card clinic-form-card mb-4"><div class="card-body">
    <h2 class="clinic-section-title">Thông tin tài khoản</h2>
    <dl class="clinic-kv">
        <dt><asp:Label ID="lblEmailCaption" runat="server" Text="Email" /></dt>
        <dd><asp:Label ID="lblEmail" runat="server" /></dd>
    </dl>
    <div class="clinic-field">
        <asp:Label ID="lblFullNameCaption" runat="server" AssociatedControlID="txtFullName" Text="Họ tên" CssClass="form-label" />
        <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" CssClass="form-control" />
        <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName" ErrorMessage="Hãy nhập họ tên." CssClass="text-danger" Display="Dynamic" ValidationGroup="profile" />
    </div>

    <asp:Panel ID="pnlPatient" runat="server" Visible="false">
        <div class="clinic-form-grid">
            <div class="clinic-field">
                <asp:Label ID="lblDob" runat="server" AssociatedControlID="txtDateOfBirth" Text="Ngày sinh" CssClass="form-label" />
                <asp:TextBox ID="txtDateOfBirth" runat="server" TextMode="Date" CssClass="form-control" />
                <asp:RangeValidator ID="rvDateOfBirth" runat="server" ControlToValidate="txtDateOfBirth" Type="Date" MinimumValue="1900-01-01" ErrorMessage="Ngày sinh phải từ năm 1900 đến hiện tại." CssClass="text-danger" Display="Dynamic" ValidationGroup="profile" CultureInvariantValues="true" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblPhone" runat="server" AssociatedControlID="txtPhone" Text="Số điện thoại" CssClass="form-label" />
                <asp:TextBox ID="txtPhone" runat="server" MaxLength="15" CssClass="form-control" />
                <asp:RegularExpressionValidator ID="revPhone" runat="server" ControlToValidate="txtPhone" ValidationExpression="^0\d{9}$" ErrorMessage="Số điện thoại phải gồm 10 chữ số và bắt đầu bằng 0." CssClass="text-danger" Display="Dynamic" ValidationGroup="profile" />
            </div>
        </div>
        <div class="clinic-form-grid">
            <div class="clinic-field">
                <asp:Label ID="lblAddress" runat="server" AssociatedControlID="txtAddress" Text="Địa chỉ" CssClass="form-label" />
                <asp:TextBox ID="txtAddress" runat="server" MaxLength="200" CssClass="form-control" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblBloodType" runat="server" AssociatedControlID="ddlBloodType" Text="Nhóm máu" CssClass="form-label" />
                <asp:DropDownList ID="ddlBloodType" runat="server" CssClass="form-select" />
            </div>
        </div>
    </asp:Panel>
    <asp:Panel ID="pnlDoctor" runat="server" Visible="false">
        <dl class="clinic-kv">
            <dt><asp:Label ID="lblSpecialtyCaption" runat="server" Text="Chuyên khoa" /></dt>
            <dd><asp:Label ID="lblSpecialty" runat="server" /></dd>
        </dl>
    </asp:Panel>

    <asp:ValidationSummary ID="vsProfile" runat="server" ValidationGroup="profile" CssClass="alert alert-danger" />
    <div class="clinic-form-actions">
        <asp:Button ID="btnSaveProfile" runat="server" Text="Lưu hồ sơ" CssClass="btn btn-primary" ValidationGroup="profile" OnClick="btnSaveProfile_Click" />
    </div>
</div></section>

<section class="card clinic-form-card"><div class="card-body">
    <h2 class="clinic-section-title">Đổi mật khẩu</h2>
    <div class="clinic-field">
        <asp:Label ID="lblCurrentPassword" runat="server" AssociatedControlID="txtCurrentPassword" Text="Mật khẩu hiện tại" CssClass="form-label" />
        <asp:TextBox ID="txtCurrentPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="form-control" placeholder="Nhập mật khẩu hiện tại" />
        <asp:RequiredFieldValidator ID="rfvCurrentPassword" runat="server" ControlToValidate="txtCurrentPassword" ErrorMessage="Hãy nhập mật khẩu hiện tại." CssClass="text-danger" Display="Dynamic" ValidationGroup="password" />
    </div>
    <div class="clinic-field">
        <asp:Label ID="lblNewPassword" runat="server" AssociatedControlID="txtNewPassword" Text="Mật khẩu mới" CssClass="form-label" />
        <asp:TextBox ID="txtNewPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="form-control" placeholder="Nhập mật khẩu mới" />
        <span class="clinic-hint">Tối thiểu 8 ký tự</span>
        <asp:RequiredFieldValidator ID="rfvNewPassword" runat="server" ControlToValidate="txtNewPassword" ErrorMessage="Hãy nhập mật khẩu mới." CssClass="text-danger" Display="Dynamic" ValidationGroup="password" />
        <asp:RegularExpressionValidator ID="revNewPassword" runat="server" ControlToValidate="txtNewPassword" ValidationExpression="^.{8,100}$" ErrorMessage="Mật khẩu mới phải có ít nhất 8 ký tự." CssClass="text-danger" Display="Dynamic" ValidationGroup="password" />
    </div>
    <div class="clinic-field">
        <asp:Label ID="lblConfirmPassword" runat="server" AssociatedControlID="txtConfirmPassword" Text="Nhập lại mật khẩu mới" CssClass="form-label" />
        <asp:TextBox ID="txtConfirmPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="form-control" placeholder="Nhập lại mật khẩu mới" />
        <asp:CompareValidator ID="cvConfirmPassword" runat="server" ControlToValidate="txtConfirmPassword" ControlToCompare="txtNewPassword" ErrorMessage="Mật khẩu nhập lại chưa khớp." CssClass="text-danger" Display="Dynamic" ValidationGroup="password" />
    </div>
    <asp:ValidationSummary ID="vsPassword" runat="server" ValidationGroup="password" CssClass="alert alert-danger" />
    <div class="clinic-form-actions">
        <asp:Button ID="btnChangePassword" runat="server" Text="Đổi mật khẩu" CssClass="btn btn-primary" ValidationGroup="password" OnClick="btnChangePassword_Click" />
    </div>
</div></section>
</asp:Content>