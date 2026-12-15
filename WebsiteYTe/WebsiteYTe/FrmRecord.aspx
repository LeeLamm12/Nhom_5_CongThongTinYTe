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
        <a href="FrmDoctorAppointments.aspx" class="clinic-rec-back">&larr; Quay lại lịch khám</a>

        <div class="clinic-rec-section">
            <div class="clinic-rec-head">Thông tin bệnh nhân</div>
            <div class="clinic-rec-body">
                <dl class="clinic-rec-info">
                    <div><dt>Bệnh nhân</dt><dd><asp:Label ID="lblPatientName" runat="server" /></dd></div>
                    <div><dt>Bác sĩ</dt><dd><asp:Label ID="lblDoctorName" runat="server" /></dd></div>
                    <div><dt>Ngày sinh</dt><dd><asp:Label ID="lblDateOfBirth" runat="server" /></dd></div>
                    <div><dt>Thời gian</dt><dd><asp:Label ID="lblScheduledAt" runat="server" /></dd></div>
                    <div><dt>Nhóm máu</dt><dd><asp:Label ID="lblBloodType" runat="server" /></dd></div>
                    <div><dt>Trạng thái lịch</dt><dd><asp:Label ID="lblAppointmentStatus" runat="server" /></dd></div>
                </dl>
            </div>
        </div>

        <asp:Panel ID="pnlUnavailable" runat="server" Visible="false" CssClass="clinic-info-box">
            Chỉ có thể tạo bệnh án khi lịch khám đã được xác nhận.
        </asp:Panel>

        <asp:Panel ID="pnlRecordForm" runat="server" Visible="false" CssClass="clinic-rec-section">
            <div class="clinic-rec-head">Bệnh án</div>
            <div class="clinic-rec-body">
                <div class="clinic-form-grid">
                    <div class="clinic-field">
                        <asp:Label ID="lblDiagnosisCaption" runat="server" AssociatedControlID="txtDiagnosisNotes" CssClass="form-label" Text="Ghi chú chẩn đoán" />
                        <asp:TextBox ID="txtDiagnosisNotes" runat="server" TextMode="MultiLine" Rows="5" MaxLength="2000" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvDiagnosis" runat="server" ControlToValidate="txtDiagnosisNotes" ErrorMessage="Hãy nhập nội dung chẩn đoán." Text="Hãy nhập nội dung chẩn đoán." CssClass="text-danger" Display="Dynamic" ValidationGroup="record" />
                    </div>
                    <div class="clinic-field">
                        <asp:Label ID="lblPrescriptionCaption" runat="server" AssociatedControlID="txtPrescription" CssClass="form-label" Text="Đơn thuốc / hướng dẫn" />
                        <asp:TextBox ID="txtPrescription" runat="server" TextMode="MultiLine" Rows="5" MaxLength="2000" CssClass="form-control" />
                    </div>
                </div>
                <asp:ValidationSummary ID="vsRecord" runat="server" CssClass="alert alert-danger mt-3" ValidationGroup="record" />
                <div class="clinic-rec-actions-end">
                    <asp:Button ID="btnSaveRecord" runat="server" Text="Lưu bệnh án" CssClass="btn btn-primary" ValidationGroup="record" OnClick="btnSaveRecord_Click" />
                </div>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlUpload" runat="server" Visible="false" CssClass="clinic-rec-section">
            <div class="clinic-rec-head">Ảnh X-quang</div>
            <div class="clinic-rec-body">
                <div class="clinic-upload-zone">
                    <div class="clinic-upload-row">
                        <asp:FileUpload ID="fuImage" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,image/jpeg,image/png" />
                        <asp:Button ID="btnUploadImage" runat="server" Text="Tải ảnh lên" CssClass="btn btn-outline-primary" OnClick="btnUploadImage_Click" CausesValidation="false" OnClientClick="return checkImageSize();" />
                    </div>
                    <div class="clinic-hint">Chỉ nhận ảnh JPG hoặc PNG, tối đa 10 MB.</div>
                </div>
                <asp:Panel ID="pnlPreview" runat="server" Visible="false" CssClass="clinic-rec-preview">
                    <p class="mb-2">Ảnh xem trước (chưa tạo lượt chẩn đoán):</p>
                    <asp:Image ID="imgPreview" runat="server" CssClass="img-fluid border rounded" Style="max-height:320px" AlternateText="Ảnh X-quang xem trước" />
                    <div class="mt-2"><asp:Button ID="btnAnalyze" runat="server" Text="Phân tích AI" CssClass="btn btn-primary" OnClick="btnAnalyze_Click" CausesValidation="false" /></div>
                </asp:Panel>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlScans" runat="server" Visible="false" CssClass="clinic-rec-section">
            <div class="clinic-rec-head">Chẩn đoán hình ảnh AI</div>
            <div class="clinic-rec-body">
                <div class="clinic-table-wrap">
                    <asp:GridView ID="gvScans" runat="server" AutoGenerateColumns="false" DataKeyNames="ScanId" CssClass="table table-hover align-middle" GridLines="None" OnRowCommand="gvScans_RowCommand" OnRowDataBound="gvScans_RowDataBound" EmptyDataText="Chưa có lượt chẩn đoán.">
                        <Columns>
                            <asp:TemplateField HeaderText="Ảnh"><ItemTemplate><asp:Image ID="imgScan" runat="server" ImageUrl='<%# SafeScanPath(Eval("ImagePath")) %>' Width="100" CssClass="img-thumbnail" AlternateText="Ảnh X-quang" /></ItemTemplate></asp:TemplateField>
                            <asp:BoundField DataField="AiLabel" HeaderText="Nhãn AI dự đoán" HtmlEncode="true" />
                            <asp:TemplateField HeaderText="Độ tin cậy"><ItemTemplate><%#: (Convert.ToDouble(Eval("Confidence")) * 100).ToString("0.##") %>%</ItemTemplate></asp:TemplateField>
                            <asp:TemplateField HeaderText="Trạng thái"><ItemTemplate><uc:StatusBadge ID="badgeScan" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField>
                            <asp:BoundField DataField="DoctorConclusion" HeaderText="Kết luận" HtmlEncode="true" />
                            <asp:BoundField DataField="RejectReason" HeaderText="Lý do bác bỏ" HtmlEncode="true" />
                            <asp:BoundField DataField="ScannedAt" HeaderText="Thời gian tải" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" />
                            <asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
                                <div class="clinic-actions">
                                    <asp:LinkButton ID="btnSelectScan" runat="server" Text="Chọn để duyệt" CommandName="SelectScan" CommandArgument='<%# Eval("ScanId") %>' CssClass="btn btn-sm btn-outline-primary" CausesValidation="false" />
                                    <asp:LinkButton ID="btnDeleteScan" runat="server" Text="Xóa" CommandName="DeleteScan" CommandArgument='<%# Eval("ScanId") %>' CssClass="btn btn-sm btn-outline-danger" CausesValidation="false" OnClientClick="return confirm('Bạn có chắc muốn xóa lượt chẩn đoán này?');" />
                                </div>
                            </ItemTemplate></asp:TemplateField>
                        </Columns>
                    </asp:GridView>
                </div>

                <asp:Panel ID="pnlReview" runat="server" Visible="false" CssClass="clinic-rec-review">
                    <div class="clinic-rec-review-title">Quyết định của bác sĩ &ndash; đang chọn lượt #<asp:Label ID="lblSelectedScan" runat="server" /></div>
                    <div class="clinic-rec-review-block">
                        <div class="clinic-rec-review-heading is-approve">Duyệt kết quả</div>
                        <asp:Label ID="lblConclusionCaption" runat="server" AssociatedControlID="txtConclusion" CssClass="form-label" Text="Kết luận bác sĩ (khi duyệt)" />
                        <asp:TextBox ID="txtConclusion" runat="server" MaxLength="1000" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvConclusion" runat="server" ControlToValidate="txtConclusion" ErrorMessage="Hãy nhập kết luận." Text="Hãy nhập kết luận." CssClass="text-danger" Display="Dynamic" ValidationGroup="approve" />
                        <div class="clinic-rec-actions-end"><asp:Button ID="btnApprove" runat="server" Text="Duyệt" CssClass="btn btn-primary" ValidationGroup="approve" OnClick="btnApprove_Click" /></div>
                    </div>
                    <div class="clinic-rec-review-block">
                        <div class="clinic-rec-review-heading is-reject">Bác bỏ kết quả</div>
                        <asp:Label ID="lblRejectReasonCaption" runat="server" AssociatedControlID="txtRejectReason" CssClass="form-label" Text="Lý do bác bỏ" />
                        <asp:TextBox ID="txtRejectReason" runat="server" MaxLength="500" CssClass="form-control" />
                        <asp:RequiredFieldValidator ID="rfvRejectReason" runat="server" ControlToValidate="txtRejectReason" ErrorMessage="Hãy nhập lý do bác bỏ." Text="Hãy nhập lý do bác bỏ." CssClass="text-danger" Display="Dynamic" ValidationGroup="reject" />
                        <div class="clinic-rec-actions-end"><asp:Button ID="btnReject" runat="server" Text="Bác bỏ" CssClass="btn btn-outline-danger" ValidationGroup="reject" OnClick="btnReject_Click" /></div>
                    </div>
                </asp:Panel>
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlReadOnly" runat="server" Visible="false" CssClass="clinic-rec-section">
            <div class="clinic-rec-head">Bệnh án (chỉ đọc)</div>
            <div class="clinic-rec-body">
                <div class="clinic-rec-read-title">Chẩn đoán</div>
                <div class="clinic-rec-readbox"><asp:Label ID="lblDiagnosisReadOnly" runat="server" /></div>
                <div class="clinic-rec-read-title">Đơn thuốc / hướng dẫn</div>
                <div class="clinic-rec-readbox"><asp:Label ID="lblPrescriptionReadOnly" runat="server" /></div>
            </div>
        </asp:Panel>

        <div class="clinic-rec-section">
            <div class="clinic-rec-head">Bệnh án trước đây của bệnh nhân tại bác sĩ này</div>
            <div class="clinic-rec-body">
                <asp:Repeater ID="rptHistory" runat="server">
                    <HeaderTemplate><div class="clinic-rec-history"></HeaderTemplate>
                    <ItemTemplate>
                        <article class="clinic-rec-history-item">
                            <div class="clinic-rec-history-date"><%#: Eval("ScheduledAt", "{0:dd/MM/yyyy HH:mm}") %></div>
                            <div><strong>Chẩn đoán:</strong> <%#: Eval("DiagnosisNotes") %></div>
                            <div><strong>Đơn thuốc:</strong> <%#: Eval("Prescription") %></div>
                        </article>
                    </ItemTemplate>
                    <FooterTemplate></div></FooterTemplate>
                </asp:Repeater>
                <asp:Label ID="lblNoHistory" runat="server" Visible="false" CssClass="clinic-hint" Text="Chưa có bệnh án trước đây." />
            </div>
        </div>
    </asp:Panel>
    <script>
    function checkImageSize() {
        var input = document.getElementById('<%= fuImage.ClientID %>');
        if (input.files && input.files.length > 0 && input.files[0].size > 10 * 1024 * 1024) {
            alert('Ảnh phải có dung lượng tối đa 10 MB.');
            return false;
        }
        return true;
    }
    </script>
</asp:Content>
