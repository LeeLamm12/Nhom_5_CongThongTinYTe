<%@ Page Title="Bệnh án" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmRecord.aspx.cs" Inherits="WebsiteYTe.FrmRecord" %>
<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>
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

        <asp:Panel ID="pnlUpload" runat="server" Visible="false" CssClass="card mb-4">
            <div class="card-header">Ảnh X-quang</div>
            <div class="card-body">
                <div class="input-group mb-3">
                    <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,image/jpeg,image/png" />
                    <asp:Button ID="btnUploadImage" runat="server" Text="Tải ảnh lên" CssClass="btn btn-outline-primary" OnClick="btnUploadImage_Click" CausesValidation="false" />
                </div>
                <asp:Panel ID="pnlPreview" runat="server" Visible="false" CssClass="mb-3">
                    <p class="mb-2">Ảnh xem trước (chưa tạo lượt chẩn đoán):</p>
                    <asp:Image ID="imgPreview" runat="server" CssClass="img-fluid border rounded" Style="max-height:320px" AlternateText="Ảnh X-quang xem trước" />
                    <div class="mt-2"><asp:Button ID="btnAnalyze" runat="server" Text="Phân tích AI" CssClass="btn btn-primary" OnClick="btnAnalyze_Click" CausesValidation="false" /></div>
                </asp:Panel>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlScans" runat="server" Visible="false" CssClass="card mb-4">
            <div class="card-header">Các lượt chẩn đoán hình ảnh</div>
            <div class="card-body">
                <asp:GridView ID="gvScans" runat="server" AutoGenerateColumns="false" DataKeyNames="ScanId" CssClass="table table-striped align-middle" GridLines="None" OnRowCommand="gvScans_RowCommand" OnRowDataBound="gvScans_RowDataBound" EmptyDataText="Chưa có lượt chẩn đoán.">
                    <Columns>
                        <asp:TemplateField HeaderText="Ảnh"><ItemTemplate><asp:Image ID="imgScan" runat="server" ImageUrl='<%# SafeScanPath(Eval("ImagePath")) %>' Width="100" CssClass="img-thumbnail" AlternateText="Ảnh X-quang" /></ItemTemplate></asp:TemplateField>
                        <asp:BoundField DataField="AiLabel" HeaderText="Kết quả AI" HtmlEncode="true" />
                        <asp:TemplateField HeaderText="Độ tin cậy"><ItemTemplate><%#: (Convert.ToDouble(Eval("Confidence")) * 100).ToString("0.##") %>%</ItemTemplate></asp:TemplateField>
                        <asp:TemplateField HeaderText="Trạng thái"><ItemTemplate><uc:StatusBadge ID="badgeScan" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField>
                        <asp:BoundField DataField="DoctorConclusion" HeaderText="Kết luận" HtmlEncode="true" />
                        <asp:BoundField DataField="RejectReason" HeaderText="Lý do bác bỏ" HtmlEncode="true" />
                        <asp:BoundField DataField="ScannedAt" HeaderText="Ngày phân tích" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
                        <asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
                            <asp:LinkButton ID="btnSelectScan" runat="server" Text="Chọn để duyệt" CommandName="SelectScan" CommandArgument='<%# Eval("ScanId") %>' CssClass="btn btn-sm btn-outline-primary me-1" CausesValidation="false" />
                            <asp:LinkButton ID="btnDeleteScan" runat="server" Text="Xóa" CommandName="DeleteScan" CommandArgument='<%# Eval("ScanId") %>' CssClass="btn btn-sm btn-outline-danger" CausesValidation="false" OnClientClick="return confirm('Bạn có chắc muốn xóa lượt chẩn đoán này?');" />
                        </ItemTemplate></asp:TemplateField>
                    </Columns>
                </asp:GridView>
                <asp:Panel ID="pnlReview" runat="server" Visible="false" CssClass="border rounded p-3 mt-3">
                    <p class="mb-2">Đang chọn lượt #<asp:Label ID="lblSelectedScan" runat="server" /></p>
                    <div class="mb-3"><asp:Label ID="lblConclusionCaption" runat="server" AssociatedControlID="txtConclusion" CssClass="form-label" Text="Kết luận bác sĩ (khi duyệt)" /><asp:TextBox ID="txtConclusion" runat="server" MaxLength="1000" CssClass="form-control" /><asp:RequiredFieldValidator ID="rfvConclusion" runat="server" ControlToValidate="txtConclusion" ErrorMessage="Hãy nhập kết luận." Text="Hãy nhập kết luận." CssClass="text-danger" Display="Dynamic" ValidationGroup="approve" /></div>
                    <div class="mb-3"><asp:Label ID="lblRejectReasonCaption" runat="server" AssociatedControlID="txtRejectReason" CssClass="form-label" Text="Lý do bác bỏ" /><asp:TextBox ID="txtRejectReason" runat="server" MaxLength="500" CssClass="form-control" /><asp:RequiredFieldValidator ID="rfvRejectReason" runat="server" ControlToValidate="txtRejectReason" ErrorMessage="Hãy nhập lý do bác bỏ." Text="Hãy nhập lý do bác bỏ." CssClass="text-danger" Display="Dynamic" ValidationGroup="reject" /></div>
                    <asp:Button ID="btnApprove" runat="server" Text="Duyệt" CssClass="btn btn-success me-2" ValidationGroup="approve" OnClick="btnApprove_Click" />
                    <asp:Button ID="btnReject" runat="server" Text="Bác bỏ" CssClass="btn btn-warning" ValidationGroup="reject" OnClick="btnReject_Click" />
                </asp:Panel>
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
                        <div class="fw-semibold"><%#: Eval("ScheduledAt", "{0:dd/MM/yyyy HH:mm}") %></div>
                        <div><strong>Chẩn đoán:</strong> <%#: Eval("DiagnosisNotes") %></div>
                        <div><strong>Đơn thuốc:</strong> <%#: Eval("Prescription") %></div>
                    </article>
                </ItemTemplate>
                <FooterTemplate></div></FooterTemplate>
            </asp:Repeater>
                <asp:Label ID="lblNoHistory" runat="server" Visible="false" CssClass="text-muted" Text="Chưa có bệnh án trước đây." />
        </section>
    </asp:Panel>
</asp:Content>
