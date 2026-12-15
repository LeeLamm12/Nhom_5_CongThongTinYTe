<%@ Page Title="Quản lý khoa" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAdminDepartments.aspx.cs" Inherits="WebsiteYTe.FrmAdminDepartments" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Quản lý khoa</h1>
<asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

<div class="clinic-table-wrap">
<asp:GridView ID="gvDepartments" runat="server" AutoGenerateColumns="false" DataKeyNames="DepartmentId" GridLines="None" CssClass="table table-hover align-middle" OnRowCommand="gvDepartments_RowCommand" EmptyDataText="Chưa có khoa.">
<Columns>
<asp:BoundField DataField="Name" HeaderText="Tên khoa" HtmlEncode="true" />
<asp:BoundField DataField="DoctorCount" HeaderText="Số bác sĩ" HtmlEncode="true" />
<asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="clinic-col-actions" HeaderStyle-CssClass="clinic-col-actions"><ItemTemplate>
    <div class="clinic-actions">
        <asp:LinkButton ID="btnEdit" runat="server" CommandName="EditDepartment" CommandArgument='<%# Eval("DepartmentId") %>' CssClass="ic-btn ic-btn-edit" ToolTip="Sửa khoa" CausesValidation="false"><span class="ic ic-pencil" aria-hidden="true"></span><span class="visually-hidden">Sửa khoa</span></asp:LinkButton>
        <asp:LinkButton ID="btnDelete" runat="server" CommandName="DeleteDepartment" CommandArgument='<%# Eval("DepartmentId") %>' CssClass="ic-btn ic-btn-delete" ToolTip="Xóa khoa" CausesValidation="false" OnClientClick="return confirm('Bạn có chắc muốn xóa khoa này?');"><span class="ic ic-trash-2" aria-hidden="true"></span><span class="visually-hidden">Xóa khoa</span></asp:LinkButton>
    </div>
</ItemTemplate></asp:TemplateField>
</Columns>
</asp:GridView>
</div>

<section class="clinic-form-card">
    <h3 class="clinic-section-title"><asp:Label ID="lblFormTitle" runat="server" Text="Thêm khoa" /></h3>
    <asp:HiddenField ID="hfDepartmentId" runat="server" Value="0" />
    <div class="clinic-field">
        <asp:Label ID="lblDepartmentName" runat="server" AssociatedControlID="txtDepartmentName" Text="Tên khoa" CssClass="form-label" />
        <asp:TextBox ID="txtDepartmentName" runat="server" MaxLength="100" CssClass="form-control" />
        <asp:RequiredFieldValidator ID="rfvDepartmentName" runat="server" ControlToValidate="txtDepartmentName" ErrorMessage="Hãy nhập tên khoa." CssClass="text-danger" Display="Dynamic" ValidationGroup="department" />
    </div>
    <div class="clinic-form-actions">
        <asp:Button ID="btnSaveDepartment" runat="server" Text="Lưu khoa" CssClass="btn btn-primary" ValidationGroup="department" OnClick="btnSaveDepartment_Click" />
        <asp:Button ID="btnClearDepartment" runat="server" Text="Làm mới" CssClass="btn btn-outline-primary" CausesValidation="false" OnClick="btnClearDepartment_Click" />
    </div>
</section>
</asp:Content>
