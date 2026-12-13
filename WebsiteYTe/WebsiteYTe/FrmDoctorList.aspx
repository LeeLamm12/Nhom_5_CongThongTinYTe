<%@ Page Title="Danh sách bác sĩ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmDoctorList.aspx.cs" Inherits="WebsiteYTe.FrmDoctorList" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h2>Danh sách bác sĩ</h2>
<div class="row g-2 mb-3"><div class="col-md-4"><asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="FilterChanged" /></div><div class="col-md-5"><asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tìm tên bác sĩ" /></div><div class="col-md-3"><asp:Button ID="btnSearch" runat="server" Text="Tìm" CssClass="btn btn-primary" OnClick="btnSearch_Click" /></div></div>
<asp:ListView ID="lsvDoctors" runat="server" DataKeyNames="DoctorId">
<LayoutTemplate><div class="row g-3"><asp:PlaceHolder ID="itemPlaceholder" runat="server" /></div></LayoutTemplate>
<ItemTemplate><div class="col-md-4"><article class="card h-100"><asp:Image runat="server" ImageUrl='<%# Eval("AvatarPath") %>' AlternateText="Ảnh bác sĩ" CssClass="card-img-top" Style="height:220px;object-fit:cover" /><div class="card-body"><h3 class="h5"><%#: Eval("FullName") %></h3><p><%#: Eval("DepartmentName") %> · <%#: Eval("Specialty") %></p><a class="btn btn-outline-primary" href='<%# "FrmBookAppointment.aspx?doctorId=" + Eval("DoctorId") %>'>Đặt lịch</a></div></article></div></ItemTemplate>
<EmptyDataTemplate><p>Chưa có bác sĩ phù hợp.</p></EmptyDataTemplate></asp:ListView>
<asp:DataPager ID="dpDoctors" runat="server" PagedControlID="lsvDoctors" PageSize="6" OnPagePropertiesChanging="dpDoctors_PagePropertiesChanging"><Fields><asp:NumericPagerField ButtonCount="7" /></Fields></asp:DataPager>
</asp:Content>
