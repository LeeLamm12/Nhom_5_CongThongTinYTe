<%@ Page Title="Thống kê" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAdminStats.aspx.cs" Inherits="WebsiteYTe.FrmAdminStats" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Thống kê tổng hợp</h2>
    <p class="clinic-hint">Chỉ hiển thị số liệu tổng hợp, không hiển thị thông tin cá nhân.</p>

    <div class="clinic-filter clinic-filter-stats">
        <div class="clinic-field">
            <asp:Label ID="lblPeriodCaption" runat="server" AssociatedControlID="ddlPeriod" CssClass="form-label" Text="Kỳ báo cáo" />
            <asp:DropDownList ID="ddlPeriod" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblYearCaption" runat="server" AssociatedControlID="ddlYear" CssClass="form-label" Text="Năm" />
            <asp:DropDownList ID="ddlYear" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field clinic-filter-submit">
            <asp:Button ID="btnApply" runat="server" Text="Xem báo cáo" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnApply_Click" />
            <asp:Button ID="btnExport" runat="server" Text="Xuất CSV" CssClass="btn btn-outline-primary" CausesValidation="false" OnClick="btnExport_Click" />
        </div>
    </div>

    <div class="clinic-kpi-row">
        <div class="clinic-kpi"><span class="clinic-kpi-label">Tổng lịch hẹn</span><asp:Label ID="lblKpiTotal" runat="server" CssClass="clinic-kpi-value" /></div>
        <div class="clinic-kpi"><span class="clinic-kpi-label">Lịch hoàn tất</span><asp:Label ID="lblKpiCompleted" runat="server" CssClass="clinic-kpi-value" /></div>
        <div class="clinic-kpi"><span class="clinic-kpi-label">Tỷ lệ hoàn tất</span><asp:Label ID="lblKpiRate" runat="server" CssClass="clinic-kpi-value" /></div>
        <div class="clinic-kpi"><span class="clinic-kpi-label">Doanh thu ghi nhận (₫)</span><asp:Label ID="lblKpiRevenue" runat="server" CssClass="clinic-kpi-value" /></div>
    </div>

    <div class="clinic-card clinic-stat-card">
        <h3 class="clinic-section-title"><asp:Label ID="lblRevenueTitle" runat="server" Text="Doanh thu theo kỳ" /></h3>
        <asp:Literal ID="litRevenueChart" runat="server" EnableViewState="false" />
        <div class="clinic-table-wrap">
            <asp:GridView ID="gvRevenue" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-hover align-middle" EmptyDataText="Chưa có dữ liệu trong kỳ này.">
                <Columns>
                    <asp:BoundField DataField="Label" HeaderText="Kỳ" HtmlEncode="true" />
                    <asp:BoundField DataField="Total" HeaderText="Tổng lịch" HtmlEncode="true" />
                    <asp:BoundField DataField="Completed" HeaderText="Hoàn tất" HtmlEncode="true" />
                    <asp:BoundField DataField="Cancelled" HeaderText="Đã hủy" HtmlEncode="true" />
                    <asp:BoundField DataField="Revenue" HeaderText="Doanh thu (₫)" DataFormatString="{0:N0}" HtmlEncode="true" />
                </Columns>
            </asp:GridView>
        </div>
        <div class="clinic-hint">Doanh thu = tổng giá dịch vụ của các lịch ở trạng thái Hoàn tất, tính theo giá dịch vụ hiện tại. Hệ thống chỉ cung cấp số liệu, không tính thuế.</div>
    </div>

    <div class="clinic-stat-grid">
        <div class="clinic-card clinic-stat-card">
            <h3 class="clinic-section-title">Lịch hẹn theo trạng thái</h3>
            <asp:Literal ID="litStatusChart" runat="server" EnableViewState="false" />
            <asp:GridView ID="gvByStatus" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-sm">
                <Columns>
                    <asp:BoundField DataField="Status" HeaderText="Trạng thái" HtmlEncode="true" />
                    <asp:BoundField DataField="Count" HeaderText="Số lượng" HtmlEncode="true" />
                </Columns>
            </asp:GridView>
        </div>
        <div class="clinic-card clinic-stat-card">
            <h3 class="clinic-section-title">Lịch hẹn theo ngày</h3>
            <asp:Literal ID="litDateChart" runat="server" EnableViewState="false" />
            <asp:GridView ID="gvByDate" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-sm">
                <Columns>
                    <asp:BoundField DataField="Date" HeaderText="Ngày" DataFormatString="{0:dd/MM/yyyy}" HtmlEncode="true" />
                    <asp:BoundField DataField="Count" HeaderText="Số lượng" HtmlEncode="true" />
                </Columns>
            </asp:GridView>
        </div>
        <div class="clinic-card clinic-stat-card">
            <h3 class="clinic-section-title">Bác sĩ theo khoa</h3>
            <asp:Literal ID="litDeptChart" runat="server" EnableViewState="false" />
            <asp:GridView ID="gvDoctorsByDepartment" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-sm">
                <Columns>
                    <asp:BoundField DataField="Department" HeaderText="Khoa" HtmlEncode="true" />
                    <asp:BoundField DataField="DoctorCount" HeaderText="Số bác sĩ" HtmlEncode="true" />
                </Columns>
            </asp:GridView>
        </div>
        <div class="clinic-card clinic-stat-card">
            <h3 class="clinic-section-title">Lượt chẩn đoán theo trạng thái</h3>
            <asp:Literal ID="litScanChart" runat="server" EnableViewState="false" />
            <asp:GridView ID="gvScansByStatus" runat="server" AutoGenerateColumns="false" GridLines="None" CssClass="table table-sm">
                <Columns>
                    <asp:BoundField DataField="Status" HeaderText="Trạng thái" HtmlEncode="true" />
                    <asp:BoundField DataField="Count" HeaderText="Số lượng" HtmlEncode="true" />
                </Columns>
            </asp:GridView>
        </div>
    </div>
</asp:Content>
