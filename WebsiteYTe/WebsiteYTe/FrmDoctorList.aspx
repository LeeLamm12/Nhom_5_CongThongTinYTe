<%@ Page Title="Danh sách bác sĩ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmDoctorList.aspx.cs" Inherits="WebsiteYTe.FrmDoctorList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Danh sách bác sĩ</h1>
<div class="card clinic-filter">
    <div class="clinic-field">
        <asp:Label runat="server" AssociatedControlID="ddlDepartment" Text="Khoa" CssClass="form-label" />
        <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" />
    </div>
    <div class="clinic-field">
        <asp:Label runat="server" AssociatedControlID="txtSearch" Text="Tìm theo tên" CssClass="form-label" />
        <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tìm tên bác sĩ" />
    </div>
    <asp:Button ID="btnSearch" runat="server" Text="Tìm" CssClass="btn btn-primary" OnClick="btnSearch_Click" />
</div>
<asp:ListView ID="lsvDoctors" runat="server" DataKeyNames="DoctorId" OnPagePropertiesChanging="dpDoctors_PagePropertiesChanging">
    <LayoutTemplate>
        <div class="clinic-table-wrap">
            <table class="table table-hover">
                <thead><tr><th>Họ và tên</th><th>Chuyên khoa</th><th>Khoa</th><th class="text-end">Thao tác</th></tr></thead>
                <tbody><asp:PlaceHolder ID="itemPlaceholder" runat="server" /></tbody>
            </table>
        </div>
    </LayoutTemplate>
    <ItemTemplate>
        <tr>
            <td><div class="clinic-person"><asp:Image runat="server" ImageUrl='<%# Eval("AvatarPath") %>' AlternateText="Ảnh bác sĩ" CssClass="clinic-avatar" /><span><%#: Eval("FullName") %></span></div></td>
            <td><%#: Eval("Specialty") %></td>
            <td><%#: Eval("DepartmentName") %></td>
            <td class="text-end"><a class="ic-btn ic-btn-primary" href='<%# "FrmBookAppointment.aspx?doctorId=" + Eval("DoctorId") %>' title="Đặt lịch khám với bác sĩ này"><span class="ic ic-calendar-plus" aria-hidden="true"></span><span class="visually-hidden">Đặt lịch khám</span></a></td>
        </tr>
    </ItemTemplate>
    <EmptyDataTemplate><p class="clinic-empty">Chưa có bác sĩ phù hợp.</p></EmptyDataTemplate>
</asp:ListView>
<div class="clinic-pager">
    <asp:DataPager ID="dpDoctors" runat="server" PagedControlID="lsvDoctors" PageSize="6">
        <Fields><asp:NumericPagerField ButtonCount="7" /></Fields>
    </asp:DataPager>
</div>
</asp:Content>
