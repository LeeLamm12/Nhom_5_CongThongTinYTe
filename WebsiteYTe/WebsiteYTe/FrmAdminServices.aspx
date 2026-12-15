<%@ Page Title="Quản lý dịch vụ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAdminServices.aspx.cs" Inherits="WebsiteYTe.FrmAdminServices" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Quản lý dịch vụ</h2>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

    <div class="clinic-filter clinic-filter-service">
        <div class="clinic-field">
            <label class="form-label" for="<%= txtSearch.ClientID %>">Tìm kiếm</label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="150" placeholder="Tìm tên dịch vụ" />
        </div>
        <div class="clinic-field">
            <label class="form-label" for="<%= ddlActive.ClientID %>">Hiển thị</label>
            <asp:DropDownList ID="ddlActive" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field clinic-filter-submit">
            <asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn btn-primary" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="clinic-table-wrap">
        <asp:GridView ID="gvServices" runat="server" AutoGenerateColumns="false" DataKeyNames="ServiceId" AllowPaging="true" PageSize="10" AllowSorting="true" GridLines="None" CssClass="table table-hover align-middle" OnPageIndexChanging="gvServices_PageIndexChanging" OnSorting="gvServices_Sorting" OnRowCommand="gvServices_RowCommand" EmptyDataText="Không có dịch vụ phù hợp.">
            <Columns>
                <asp:BoundField DataField="Name" HeaderText="Tên dịch vụ" HtmlEncode="true" />
                <asp:BoundField DataField="Description" HeaderText="Mô tả" HtmlEncode="true" />
                <asp:BoundField DataField="Price" HeaderText="Giá (₫)" DataFormatString="{0:N0}" HtmlEncode="true" SortExpression="Price" />
                <asp:TemplateField HeaderText="Hiển thị">
                    <ItemTemplate>
                        <span class='clinic-state-pill <%# Convert.ToBoolean(Eval("IsActive")) ? "is-active" : "is-locked" %>'><%#: Convert.ToBoolean(Eval("IsActive")) ? "Đang hiện" : "Đang ẩn" %></span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="clinic-col-actions" HeaderStyle-CssClass="clinic-col-actions">
                    <ItemTemplate>
                        <div class="clinic-actions">
                            <asp:LinkButton ID="btnEditService" runat="server" CommandName="EditService" CommandArgument='<%# Eval("ServiceId") %>' CssClass="ic-btn ic-btn-edit" ToolTip="Sửa dịch vụ" CausesValidation="false"><span class="ic ic-pencil" aria-hidden="true"></span><span class="visually-hidden">Sửa dịch vụ</span></asp:LinkButton>
                            <asp:LinkButton ID="btnToggleService" runat="server" CommandName="ToggleService" CommandArgument='<%# Eval("ServiceId") %>' CssClass='<%# Convert.ToBoolean(Eval("IsActive")) ? "ic-btn ic-btn-hide" : "ic-btn ic-btn-show" %>' ToolTip='<%# Convert.ToBoolean(Eval("IsActive")) ? "Ẩn dịch vụ" : "Hiện dịch vụ" %>' CausesValidation="false"><span class='ic <%# Convert.ToBoolean(Eval("IsActive")) ? "ic-eye-off" : "ic-eye" %>' aria-hidden="true"></span><span class="visually-hidden"><%# Convert.ToBoolean(Eval("IsActive")) ? "Ẩn dịch vụ" : "Hiện dịch vụ" %></span></asp:LinkButton>
                            <asp:LinkButton ID="btnDeleteService" runat="server" CommandName="DeleteService" CommandArgument='<%# Eval("ServiceId") %>' CssClass="ic-btn ic-btn-delete" ToolTip="Xóa dịch vụ" CausesValidation="false" OnClientClick="return confirm('Bạn có chắc muốn xóa dịch vụ này?');"><span class="ic ic-trash-2" aria-hidden="true"></span><span class="visually-hidden">Xóa dịch vụ</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerStyle CssClass="clinic-grid-pager" />
        </asp:GridView>
    </div>

    <section class="clinic-form-card clinic-form-narrow">
        <h3 class="clinic-section-title"><asp:Label ID="lblFormTitle" runat="server" Text="Thêm dịch vụ" /></h3>
        <asp:HiddenField ID="hfServiceId" runat="server" Value="0" />
        <div class="clinic-field">
            <asp:Label ID="lblName" runat="server" AssociatedControlID="txtName" Text="Tên dịch vụ" CssClass="form-label" />
            <asp:TextBox ID="txtName" runat="server" MaxLength="150" CssClass="form-control" />
            <asp:RequiredFieldValidator ID="rfvName" runat="server" ControlToValidate="txtName" ErrorMessage="Hãy nhập tên dịch vụ." CssClass="text-danger" Display="Dynamic" ValidationGroup="service" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblDescription" runat="server" AssociatedControlID="txtDescription" Text="Mô tả" CssClass="form-label" />
            <asp:TextBox ID="txtDescription" runat="server" TextMode="MultiLine" Rows="3" MaxLength="1000" CssClass="form-control" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblPrice" runat="server" AssociatedControlID="txtPrice" Text="Giá (VND)" CssClass="form-label" />
            <asp:TextBox ID="txtPrice" runat="server" MaxLength="12" CssClass="form-control" />
            <asp:RequiredFieldValidator ID="rfvPrice" runat="server" ControlToValidate="txtPrice" ErrorMessage="Hãy nhập giá." CssClass="text-danger" Display="Dynamic" ValidationGroup="service" />
            <asp:RegularExpressionValidator ID="revPrice" runat="server" ControlToValidate="txtPrice" ValidationExpression="^\d{1,12}$" ErrorMessage="Giá phải là số nguyên không âm." CssClass="text-danger" Display="Dynamic" ValidationGroup="service" />
        </div>
        <div class="clinic-form-actions">
            <asp:Button ID="btnSaveService" runat="server" Text="Lưu dịch vụ" CssClass="btn btn-primary" ValidationGroup="service" OnClick="btnSaveService_Click" />
            <asp:Button ID="btnClearService" runat="server" Text="Làm mới" CssClass="btn btn-outline-primary" CausesValidation="false" OnClick="btnClearService_Click" />
        </div>
    </section>
</asp:Content>
