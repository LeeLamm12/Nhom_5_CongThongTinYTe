<%@ Page Title="Bệnh án" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmRecord.aspx.cs" Inherits="WebsiteYTe.FrmRecord" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Bệnh án và hỗ trợ chẩn đoán</h2>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />
    <asp:Panel ID="pnlNotFound" runat="server" Visible="false" CssClass="alert alert-warning">
        <asp:Label ID="lblNotFound" runat="server" />
        <a href="FrmDoctorAppointments.aspx" class="alert-link">Quay lại lịch khám</a>
    </asp:Panel>

    <asp:Panel ID="pnlRecord" runat="server" Visible="false">
        <div class="card mb-4">
            <div class="card-header">Thông tin lịch khám</div>
            <div class="card-body">
                <dl class="row mb-0">
                    <dt class="col-sm-3">Bệnh nhân</dt><dd class="col-sm-9"><asp:Label ID="lblPatientName" runat="server" /></dd>
                    <dt class="col-sm-3">Ngày sinh</dt><dd class="col-sm-9"><asp:Label ID="lblDateOfBirth" runat="server" /></dd>
                    <dt class="col-sm-3">Nhóm máu</dt><dd class="col-sm-9"><asp:Label ID="lblBloodType" runat="server" /></dd>
                    <dt class="col-sm-3">Bác sĩ</dt><dd class="col-sm-9"><asp:Label ID="lblDoctorName" runat="server" /></dd>
                    <dt class="col-sm-3">Thời gian</dt><dd class="col-sm-9"><asp:Label ID="lblScheduledAt" runat="server" /></dd>
                    <dt class="col-sm-3">Trạng thái lịch</dt><dd class="col-sm-9"><asp:Label ID="lblAppointmentStatus" runat="server" /></dd>
                </dl>
            </div>
        </div>

        <asp:Panel ID="pnlUnavailable" runat="server" Visible="false" CssClass="alert alert-info">
            Chỉ có thể tạo bệnh án khi lịch khám đã được xác nhận.
        </asp:Panel>

        <asp:Panel ID="pnlRecordForm" runat="server" Visible="false" CssClass="card mb-4">
            <div class="card-header">Nội dung bệnh án</div>
            <div class="card-body">
                <div class="mb-3">
                    <asp:Label ID="lblDiagnosisCaption" runat="server" AssociatedControlID="txtDiagnosisNotes" CssClass="form-label" Text="Chẩn đoán" />
                    <asp:TextBox ID="txtDiagnosisNotes" runat="server" TextMode="MultiLine" Rows="4" MaxLength="2000" CssClass="form-control" />
                    <asp:RequiredFieldValidator ID="rfvDiagnosis" runat="server" ControlToValidate="txtDiagnosisNotes" ErrorMessage="Hãy nhập nội dung chẩn đoán." Text="Hãy nhập nội dung chẩn đoán." CssClass="text-danger" Display="Dynamic" ValidationGroup="record" />
                </div>
                <div class="mb-3">
                    <asp:Label ID="lblPrescriptionCaption" runat="server" AssociatedControlID="txtPrescription" CssClass="form-label" Text="Đơn thuốc / hướng dẫn" />
                    <asp:TextBox ID="txtPrescription" runat="server" TextMode="MultiLine" Rows="4" MaxLength="2000" CssClass="form-control" />
                </div>
                <asp:ValidationSummary ID="vsRecord" runat="server" CssClass="alert alert-danger" ValidationGroup="record" />
                <asp:Button ID="btnSaveRecord" runat="server" Text="Lưu bệnh án" CssClass="btn btn-primary" ValidationGroup="record" OnClick="btnSaveRecord_Click" />
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlReadOnly" runat="server" Visible="false" CssClass="card mb-4">
            <div class="card-header">Bệnh án (chỉ đọc)</div>
            <div class="card-body">
                <h3 class="h6">Chẩn đoán</h3><asp:Label ID="lblDiagnosisReadOnly" runat="server" /><hr />
                <h3 class="h6">Đơn thuốc / hướng dẫn</h3><asp:Label ID="lblPrescriptionReadOnly" runat="server" />
            </div>
        </asp:Panel>

        <section class="mt-4">
            <h3 class="h5">Bệnh án trước đây của bệnh nhân tại bác sĩ này</h3>
            <asp:Repeater ID="rptHistory" runat="server">
                <HeaderTemplate><div class="list-group"></HeaderTemplate>
                <ItemTemplate>
                    <article class="list-group-item">
                        <div class="fw-semibold"><%: Eval("ScheduledAt", "{0:dd/MM/yyyy HH:mm}") %></div>
                        <div><strong>Chẩn đoán:</strong> <%: Eval("DiagnosisNotes") %></div>
                        <div><strong>Đơn thuốc:</strong> <%: Eval("Prescription") %></div>
                    </article>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
            <asp:Label ID="lblNoHistory" runat="server" Visible="false" CssClass="text-muted" Text="Chưa có bệnh án trước đây." />
        </section>
    </asp:Panel>
</asp:Content>
