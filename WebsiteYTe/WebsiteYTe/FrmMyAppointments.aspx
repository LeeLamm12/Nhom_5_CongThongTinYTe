<%@ Page Title="Lịch hẹn của tôi" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmMyAppointments.aspx.cs" Inherits="WebsiteYTe.FrmMyAppointments" %>
<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h2>Lịch hẹn của tôi</h2><asp:Label ID="lblMsg" runat="server" EnableViewState="false" />
<div class="mb-3"><asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select d-inline-block w-auto" AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged" /></div>
<asp:GridView ID="gvAppointments" runat="server" AutoGenerateColumns="false" DataKeyNames="AppointmentId" AllowPaging="true" PageSize="10" CssClass="table table-striped" OnPageIndexChanging="gvAppointments_PageIndexChanging" OnRowCommand="gvAppointments_RowCommand" EmptyDataText="Chưa có lịch hẹn."><Columns>
<asp:BoundField DataField="ScheduledAt" HeaderText="Ngày giờ" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" /><asp:BoundField DataField="DoctorName" HeaderText="Bác sĩ" HtmlEncode="true" /><asp:BoundField DataField="DepartmentName" HeaderText="Khoa" HtmlEncode="true" /><asp:BoundField DataField="ServiceName" HeaderText="Dịch vụ" HtmlEncode="true" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate><uc:StatusBadge ID="badgeStatus" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField><asp:BoundField DataField="Notes" HeaderText="Ghi chú" HtmlEncode="true" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate><asp:LinkButton ID="btnCancel" runat="server" Text="Hủy" CommandName="CancelAppointment" CommandArgument='<%# Eval("AppointmentId") %>' CssClass="btn btn-sm btn-outline-danger" CausesValidation="false" Visible='<%# Convert.ToBoolean(Eval("CanCancel")) %>' /><asp:HyperLink ID="hplRecord" runat="server" Text="Xem bệnh án" CssClass="btn btn-sm btn-outline-primary" NavigateUrl='<%# "FrmMyRecords.aspx?appointmentId=" + Eval("AppointmentId") %>' Visible='<%# Convert.ToBoolean(Eval("IsCompleted")) %>' /></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView>
<div class="mt-3"><asp:Label ID="lblReason" runat="server" AssociatedControlID="txtCancelReason" Text="Lý do hủy (không bắt buộc)" CssClass="form-label" /><asp:TextBox ID="txtCancelReason" runat="server" MaxLength="300" CssClass="form-control" /></div>
</asp:Content>
