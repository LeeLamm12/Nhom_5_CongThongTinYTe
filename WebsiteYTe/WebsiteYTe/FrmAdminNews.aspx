<%@ Page Title="Quản lý tin tức" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAdminNews.aspx.cs" Inherits="WebsiteYTe.FrmAdminNews" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Quản lý tin tức</h2>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

    <div class="clinic-info-box">Nội dung được lưu dưới dạng văn bản và mã hóa khi hiển thị. ASP.NET giữ kiểm tra yêu cầu mặc định; một số chuỗi HTML có thể bị từ chối khi gửi biểu mẫu.</div>

    <div class="clinic-filter clinic-filter-news">
        <div class="clinic-field">
            <label class="form-label" for="<%= txtSearch.ClientID %>">Tìm kiếm</label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="200" placeholder="Tìm tiêu đề" />
        </div>
        <div class="clinic-field clinic-filter-submit">
            <asp:Button ID="btnFilter" runat="server" Text="Tìm" CssClass="btn btn-primary" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="clinic-table-wrap">
        <asp:GridView ID="gvNews" runat="server" AutoGenerateColumns="false" DataKeyNames="NewsId" AllowPaging="true" PageSize="10" AllowSorting="true" GridLines="None" CssClass="table table-hover align-middle" OnPageIndexChanging="gvNews_PageIndexChanging" OnSorting="gvNews_Sorting" OnRowCommand="gvNews_RowCommand" EmptyDataText="Chưa có tin tức.">
            <Columns>
                <asp:BoundField DataField="Title" HeaderText="Tiêu đề" HtmlEncode="true" />
                <asp:BoundField DataField="PostedAt" HeaderText="Ngày đăng" DataFormatString="{0:dd/MM/yyyy HH:mm}" HtmlEncode="true" SortExpression="PostedAt" />
                <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="clinic-col-actions" HeaderStyle-CssClass="clinic-col-actions">
                    <ItemTemplate>
                        <div class="clinic-actions">
                            <asp:LinkButton ID="btnEditNews" runat="server" CommandName="EditNews" CommandArgument='<%# Eval("NewsId") %>' CssClass="ic-btn ic-btn-edit" ToolTip="Sửa tin tức" CausesValidation="false"><span class="ic ic-pencil" aria-hidden="true"></span><span class="visually-hidden">Sửa tin tức</span></asp:LinkButton>
                            <asp:LinkButton ID="btnDeleteNews" runat="server" CommandName="DeleteNews" CommandArgument='<%# Eval("NewsId") %>' CssClass="ic-btn ic-btn-delete" ToolTip="Xóa tin tức" CausesValidation="false" OnClientClick="return confirm('Bạn có chắc muốn xóa tin này?');"><span class="ic ic-trash-2" aria-hidden="true"></span><span class="visually-hidden">Xóa tin tức</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerStyle CssClass="clinic-grid-pager" />
        </asp:GridView>
    </div>

    <section class="clinic-form-card">
        <h3 class="clinic-section-title"><asp:Label ID="lblFormTitle" runat="server" Text="Thêm tin" /></h3>
        <asp:HiddenField ID="hfNewsId" runat="server" Value="0" />
        <div class="clinic-field">
            <asp:Label ID="lblTitle" runat="server" AssociatedControlID="txtTitle" Text="Tiêu đề" CssClass="form-label" />
            <asp:TextBox ID="txtTitle" runat="server" MaxLength="200" CssClass="form-control" />
            <asp:RequiredFieldValidator ID="rfvTitle" runat="server" ControlToValidate="txtTitle" ErrorMessage="Hãy nhập tiêu đề." CssClass="text-danger" Display="Dynamic" ValidationGroup="news" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblSummary" runat="server" AssociatedControlID="txtSummary" Text="Tóm tắt" CssClass="form-label" />
            <asp:TextBox ID="txtSummary" runat="server" TextMode="MultiLine" Rows="2" MaxLength="500" CssClass="form-control" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblContent" runat="server" AssociatedControlID="txtContent" Text="Nội dung văn bản thuần" CssClass="form-label" />
            <asp:TextBox ID="txtContent" runat="server" TextMode="MultiLine" Rows="8" CssClass="form-control" />
            <asp:RequiredFieldValidator ID="rfvContent" runat="server" ControlToValidate="txtContent" ErrorMessage="Hãy nhập nội dung." CssClass="text-danger" Display="Dynamic" ValidationGroup="news" />
        </div>
        <div class="clinic-form-actions">
            <asp:Button ID="btnSaveNews" runat="server" Text="Lưu tin" CssClass="btn btn-primary" ValidationGroup="news" OnClick="btnSaveNews_Click" />
            <asp:Button ID="btnClearNews" runat="server" Text="Làm mới" CssClass="btn btn-outline-primary" CausesValidation="false" OnClick="btnClearNews_Click" />
        </div>
    </section>
</asp:Content>
