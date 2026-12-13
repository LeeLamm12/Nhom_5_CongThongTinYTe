<%@ Page Title="Bệnh án của tôi" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmMyRecords.aspx.cs" Inherits="WebsiteYTe.FrmMyRecords" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Bệnh án của tôi</h1>
<asp:Label ID="lblMsg" runat="server" EnableViewState="false" />
<asp:Label ID="lblNoRecords" runat="server" Visible="false" Text="Chưa có bệnh án hoàn tất." CssClass="clinic-empty" />
<asp:Repeater ID="rptRecords" runat="server">
<ItemTemplate>
<article class="card clinic-record">
    <div class="clinic-record-head">
        <strong><%#: Eval("ScheduledAt", "{0:dd/MM/yyyy HH:mm}") %></strong>
        <span>Bác sĩ <%#: Eval("DoctorName") %></span>
    </div>
    <div class="clinic-record-body">
        <h2 class="clinic-section-title">Ghi chú chẩn đoán</h2>
        <p class="clinic-textbox"><%#: Eval("DiagnosisNotes") %></p>
        <h2 class="clinic-section-title">Đơn thuốc / hướng dẫn</h2>
        <p class="clinic-textbox"><%#: Eval("Prescription") %></p>
        <h2 class="clinic-section-title">Kết quả hình ảnh đã được duyệt</h2>
        <asp:Repeater ID="rptScans" runat="server" DataSource='<%# Eval("Scans") %>'>
            <ItemTemplate>
                <div class="clinic-scan">
                    <asp:Image ID="imgScan" runat="server" ImageUrl='<%# Eval("ImagePath") %>' CssClass="clinic-scan-img" AlternateText="Ảnh X-quang" />
                    <div class="clinic-scan-info">
                        <p><strong>Kết quả AI:</strong> <%#: Eval("AiLabel") %> (<%#: (Convert.ToDouble(Eval("Confidence")) * 100).ToString("0.##") %>%)</p>
                        <p><strong>Kết luận bác sĩ:</strong> <%#: Eval("DoctorConclusion") %></p>
                        <p class="clinic-disclaimer">Kết quả AI chỉ mang tính gợi ý. Kết luận của bác sĩ là quyết định cuối cùng.</p>
                    </div>
                </div>
            </ItemTemplate>
        </asp:Repeater>
    </div>
</article>
</ItemTemplate>
</asp:Repeater>
</asp:Content>