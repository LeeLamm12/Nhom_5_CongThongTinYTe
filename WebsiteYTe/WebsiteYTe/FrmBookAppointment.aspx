<%@ Page Title="Đặt lịch khám" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmBookAppointment.aspx.cs" Inherits="WebsiteYTe.FrmBookAppointment" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Đặt lịch khám</h2>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

    <asp:Panel ID="pnlUnavailable" runat="server" Visible="false" CssClass="alert alert-warning">
        <asp:Label ID="lblUnavailable" runat="server" />
        <asp:HyperLink ID="hplDoctorList" runat="server" NavigateUrl="~/FrmDoctorList.aspx" Text="Quay lại danh sách bác sĩ" CssClass="alert-link" />
    </asp:Panel>

    <asp:Panel ID="pnlBooking" runat="server" Visible="false" CssClass="card shadow-sm">
        <div class="card-body">
            <h3 class="h5">Thông tin bác sĩ</h3>
            <dl class="row">
                <dt class="col-sm-3">Bác sĩ</dt><dd class="col-sm-9"><asp:Label ID="lblDoctorName" runat="server" /></dd>
                <dt class="col-sm-3">Khoa</dt><dd class="col-sm-9"><asp:Label ID="lblDepartment" runat="server" /></dd>
                <dt class="col-sm-3">Chuyên khoa</dt><dd class="col-sm-9"><asp:Label ID="lblSpecialty" runat="server" /></dd>
            </dl>

            <div class="mb-3">
                <asp:Label ID="lblServiceCaption" runat="server" AssociatedControlID="ddlService" CssClass="form-label" Text="Dịch vụ khám" />
                <asp:DropDownList ID="ddlService" runat="server" CssClass="form-select" />
                <asp:RequiredFieldValidator ID="rfvService" runat="server" ControlToValidate="ddlService" InitialValue="" ErrorMessage="Hãy chọn dịch vụ." Text="Hãy chọn dịch vụ." CssClass="text-danger" ValidationGroup="booking" />
            </div>

            <div class="mb-3">
                <asp:Label ID="lblDateCaption" runat="server" AssociatedControlID="txtDate" CssClass="form-label" Text="Ngày khám" />
                <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="form-control" AutoPostBack="true" CausesValidation="false" OnTextChanged="txtDate_TextChanged" />
                <asp:RequiredFieldValidator ID="rfvDate" runat="server" ControlToValidate="txtDate" ErrorMessage="Hãy chọn ngày khám." Text="Hãy chọn ngày khám." CssClass="text-danger" ValidationGroup="booking" />
            </div>

            <div class="mb-3">
                <asp:Label ID="lblTimeCaption" runat="server" AssociatedControlID="ddlTime" CssClass="form-label" Text="Khung giờ còn trống" />
                <asp:DropDownList ID="ddlTime" runat="server" CssClass="form-select" />
                <asp:RequiredFieldValidator ID="rfvTime" runat="server" ControlToValidate="ddlTime" InitialValue="" ErrorMessage="Hãy chọn khung giờ." Text="Hãy chọn khung giờ." CssClass="text-danger" ValidationGroup="booking" />
            </div>

            <asp:CustomValidator ID="cvSlot" runat="server" ControlToValidate="txtDate" OnServerValidate="cvSlot_ServerValidate" ErrorMessage="Ngày giờ phải ở tương lai và thuộc khung 30 phút hợp lệ." Text="Ngày giờ phải ở tương lai và thuộc khung 30 phút hợp lệ." CssClass="text-danger d-block" ValidationGroup="booking" />

            <div class="mb-3">
                <asp:Label ID="lblNotesCaption" runat="server" AssociatedControlID="txtNotes" CssClass="form-label" Text="Ghi chú (không bắt buộc)" />
                <asp:TextBox ID="txtNotes" runat="server" TextMode="MultiLine" Rows="3" MaxLength="500" CssClass="form-control" />
            </div>

            <asp:ValidationSummary ID="vsBooking" runat="server" CssClass="alert alert-danger" ValidationGroup="booking" />
            <asp:Button ID="btnBook" runat="server" Text="Đặt lịch" CssClass="btn btn-primary" ValidationGroup="booking" OnClick="btnBook_Click" />
            <asp:HyperLink ID="hplMyAppointments" runat="server" NavigateUrl="~/FrmMyAppointments.aspx" Text="Xem lịch của tôi" Visible="false" CssClass="btn btn-outline-primary ms-2" />
        </div>
    </asp:Panel>
</asp:Content>
