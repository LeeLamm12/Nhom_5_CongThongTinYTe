<%@ Page Title="Lịch khám của bác sĩ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmDoctorAppointments.aspx.cs" Inherits="WebsiteYTe.FrmDoctorAppointments" %>
<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Lịch khám của tôi</h2>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

    <div class="clinic-filter clinic-filter-doctor">
        <div class="clinic-field">
            <asp:Label ID="lblSearchCaption" runat="server" AssociatedControlID="txtSearch" CssClass="form-label" Text="Tìm bệnh nhân" />
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tìm theo tên bệnh nhân" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblDateCaption" runat="server" AssociatedControlID="txtDate" CssClass="form-label" Text="Ngày khám" />
            <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="form-control" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblStatusCaption" runat="server" AssociatedControlID="ddlStatus" CssClass="form-label" Text="Trạng thái" />
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field clinic-filter-submit">
            <asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="clinic-cancel-box">
        <asp:Label ID="lblCancelCaption" runat="server" AssociatedControlID="txtCancelReason" Text="Lý do hủy lịch" CssClass="form-label" />
        <asp:TextBox ID="txtCancelReason" runat="server" CssClass="form-control" MaxLength="300" placeholder="Nhập lý do hủy lịch" />
        <asp:RequiredFieldValidator ID="rfvCancelReason" runat="server" ControlToValidate="txtCancelReason" ErrorMessage="Hãy nhập lý do hủy lịch." Text="Hãy nhập lý do hủy lịch." CssClass="text-danger" Display="Dynamic" ValidationGroup="cancel" />
        <div class="clinic-hint">Nhập lý do trước khi bấm Hủy lịch ở dòng lịch tương ứng.</div>
    </div>

    <div class="clinic-table-wrap">
        <asp:GridView ID="gvAppointments" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10" AllowSorting="true" DataKeyNames="AppointmentId" GridLines="None" CssClass="table table-hover align-middle" OnPageIndexChanging="gvAppointments_PageIndexChanging" OnSorting="gvAppointments_Sorting" OnRowCommand="gvAppointments_RowCommand" EmptyDataText="Chưa có lịch khám phù hợp.">
            <Columns>
                <asp:BoundField DataField="ScheduledAt" HeaderText="Thời gian khám" SortExpression="ScheduledAt" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Bệnh nhân" SortExpression="PatientName"><ItemTemplate><%#: Eval("PatientName") %></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Dịch vụ"><ItemTemplate><%#: Eval("ServiceName") %></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái" SortExpression="Status"><ItemTemplate><uc:StatusBadge ID="ucStatus" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Lý do khám"><ItemTemplate><div class="clinic-note-cell"><%#: Eval("Notes") %></div></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Lý do hủy"><ItemTemplate><div class="clinic-note-cell"><%#: Eval("CancelReason") %></div></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="clinic-actions">
                            <asp:LinkButton ID="btnConfirm" runat="server" Text="Xác nhận" CssClass="btn btn-sm btn-primary" CommandName="Confirm" CommandArgument='<%# Eval("AppointmentId") %>' Visible='<%# CanConfirm(Eval("Status")) %>' CausesValidation="false" />
                            <asp:LinkButton ID="btnComplete" runat="server" Text="Hoàn tất" CssClass="btn btn-sm btn-success" CommandName="Complete" CommandArgument='<%# Eval("AppointmentId") %>' Visible='<%# CanComplete(Eval("Status")) %>' CausesValidation="false" />
                            <asp:HyperLink ID="hplRecord" runat="server" Text="Khám/Bệnh án" CssClass="btn btn-sm btn-outline-primary" NavigateUrl='<%# "~/FrmRecord.aspx?appointmentId=" + Eval("AppointmentId") %>' Visible='<%# CanOpenRecord(Eval("Status")) %>' />
                            <asp:LinkButton ID="btnCancel" runat="server" Text="Hủy lịch" CssClass="btn btn-sm btn-outline-danger" CommandName="CancelAppointment" CommandArgument='<%# Eval("AppointmentId") %>' Visible='<%# CanCancel(Eval("Status"), Eval("HasMedicalRecord")) %>' ValidationGroup="cancel" />
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerSettings Mode="NumericFirstLast" />
            <PagerStyle CssClass="clinic-grid-pager" />
        </asp:GridView>
    </div>
</asp:Content>