<%@ Page Title="Lịch hẹn của tôi" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmMyAppointments.aspx.cs" Inherits="WebsiteYTe.FrmMyAppointments" %>
<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Lịch hẹn của tôi</h1>
<asp:Label ID="lblMsg" runat="server" EnableViewState="false" />
<div class="card clinic-filter">
    <div class="clinic-field">
        <asp:Label runat="server" AssociatedControlID="ddlStatus" Text="Trạng thái" CssClass="form-label" />
        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged" />
    </div>
    <div class="clinic-field clinic-field-wide">
        <asp:Label ID="lblReason" runat="server" AssociatedControlID="txtCancelReason" Text="Lý do hủy (không bắt buộc)" CssClass="form-label" />
        <asp:TextBox ID="txtCancelReason" runat="server" MaxLength="300" CssClass="form-control" placeholder="Nhập lý do nếu bạn muốn, rồi bấm Hủy ở lịch cần hủy" />
    </div>
</div>
<div class="clinic-table-wrap">
<asp:GridView ID="gvAppointments" runat="server" AutoGenerateColumns="false" DataKeyNames="AppointmentId" AllowPaging="true" PageSize="10" GridLines="None" CssClass="table table-hover" OnPageIndexChanging="gvAppointments_PageIndexChanging" OnRowCommand="gvAppointments_RowCommand" EmptyDataText="Chưa có lịch hẹn.">
<PagerStyle CssClass="clinic-grid-pager" />
<Columns>
<asp:BoundField DataField="ScheduledAt" HeaderText="Ngày giờ" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
<asp:BoundField DataField="DoctorName" HeaderText="Bác sĩ" HtmlEncode="true" />
<asp:BoundField DataField="DepartmentName" HeaderText="Khoa" HtmlEncode="true" />
<asp:BoundField DataField="ServiceName" HeaderText="Dịch vụ" HtmlEncode="true" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate><uc:StatusBadge ID="badgeStatus" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="Notes" HeaderText="Ghi chú" HtmlEncode="true" />
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
    <asp:LinkButton ID="btnCancel" runat="server" Text="Hủy lịch" CommandName="CancelAppointment" CommandArgument='<%# Eval("AppointmentId") %>' CssClass="btn btn-sm btn-outline-danger" CausesValidation="false" Visible='<%# Convert.ToBoolean(Eval("CanCancel")) %>' />
    <asp:HyperLink ID="hplRecord" runat="server" Text="Xem bệnh án" CssClass="btn btn-sm btn-outline-primary" NavigateUrl='<%# "FrmMyRecords.aspx?appointmentId=" + Eval("AppointmentId") %>' Visible='<%# Convert.ToBoolean(Eval("IsCompleted")) %>' />
</ItemTemplate></asp:TemplateField>
</Columns>
</asp:GridView>
</div>
</asp:Content>