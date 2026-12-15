<%@ Page Title="Quản lý người dùng" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmAdminUsers.aspx.cs" Inherits="WebsiteYTe.FrmAdminUsers" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"><script type="text/javascript">function previewDoctorAvatar(input){if(!input.files||!input.files[0])return;var reader=new FileReader();reader.onload=function(e){var img=document.getElementById('<%= imgAvatarPreview.ClientID %>');img.src=e.target.result;img.style.display='';};reader.readAsDataURL(input.files[0]);}</script></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h2 class="mb-3">Quản lý tài khoản</h2>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

    <div class="clinic-filter clinic-filter-admin">
        <div class="clinic-field">
            <label class="form-label" for="<%= txtSearch.ClientID %>">Tìm kiếm</label>
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tìm họ tên hoặc email" />
        </div>
        <div class="clinic-field">
            <label class="form-label" for="<%= ddlRoleFilter.ClientID %>">Vai trò</label>
            <asp:DropDownList ID="ddlRoleFilter" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field">
            <label class="form-label" for="<%= ddlLockFilter.ClientID %>">Trạng thái</label>
            <asp:DropDownList ID="ddlLockFilter" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field clinic-filter-submit">
            <asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn btn-primary" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="clinic-table-wrap">
        <asp:GridView ID="gvUsers" runat="server" AutoGenerateColumns="false" DataKeyNames="UserId" AllowPaging="true" PageSize="10" AllowSorting="true" GridLines="None" CssClass="table table-hover align-middle" OnPageIndexChanging="gvUsers_PageIndexChanging" OnSorting="gvUsers_Sorting" OnRowCommand="gvUsers_RowCommand" EmptyDataText="Không có người dùng phù hợp.">
            <Columns>
                <asp:BoundField DataField="FullName" HeaderText="Họ và tên" SortExpression="FullName" HtmlEncode="true" />
                <asp:BoundField DataField="Email" HeaderText="Email" HtmlEncode="true" />
                <asp:BoundField DataField="Role" HeaderText="Vai trò" HtmlEncode="true" />
                <asp:TemplateField HeaderText="Trạng thái">
                    <ItemTemplate>
                        <span class='clinic-state-pill <%# Convert.ToBoolean(Eval("IsLocked")) ? "is-locked" : "is-active" %>'><%#: Convert.ToBoolean(Eval("IsLocked")) ? "Đã khóa" : "Hoạt động" %></span>
                    </ItemTemplate>
                </asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác" ItemStyle-CssClass="clinic-col-actions" HeaderStyle-CssClass="clinic-col-actions">
                    <ItemTemplate>
                        <div class="clinic-actions">
                            <asp:LinkButton ID="btnEditDoctor" runat="server" CommandName="EditDoctor" CommandArgument='<%# Eval("UserId") %>' CssClass="ic-btn ic-btn-edit" ToolTip="Sửa thông tin bác sĩ" Visible='<%# Convert.ToBoolean(Eval("IsDoctor")) %>' CausesValidation="false"><span class="ic ic-pencil" aria-hidden="true"></span><span class="visually-hidden">Sửa thông tin bác sĩ</span></asp:LinkButton>
                            <asp:LinkButton ID="btnToggleLock" runat="server" CommandName="ToggleLock" CommandArgument='<%# Eval("UserId") %>' CssClass='<%# Convert.ToBoolean(Eval("IsLocked")) ? "ic-btn ic-btn-unlock" : "ic-btn ic-btn-lock" %>' ToolTip='<%# Convert.ToBoolean(Eval("IsLocked")) ? "Mở khóa tài khoản" : "Khóa tài khoản" %>' CausesValidation="false"><span class='ic <%# Convert.ToBoolean(Eval("IsLocked")) ? "ic-unlock" : "ic-lock" %>' aria-hidden="true"></span><span class="visually-hidden"><%# Convert.ToBoolean(Eval("IsLocked")) ? "Mở khóa tài khoản" : "Khóa tài khoản" %></span></asp:LinkButton>
                            <asp:LinkButton ID="btnDeleteUser" runat="server" CommandName="DeleteUser" CommandArgument='<%# Eval("UserId") %>' CssClass="ic-btn ic-btn-delete" ToolTip="Xóa người dùng" CausesValidation="false" OnClientClick="return confirm('Bạn có chắc muốn xóa người dùng này?');"><span class="ic ic-trash-2" aria-hidden="true"></span><span class="visually-hidden">Xóa người dùng</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerStyle CssClass="clinic-grid-pager" />
        </asp:GridView>
    </div>

    <div class="clinic-form-card">
        <h3 class="clinic-section-title"><asp:Label ID="lblFormTitle" runat="server" Text="Thêm bác sĩ" /></h3>
        <asp:HiddenField ID="hfEditUserId" runat="server" Value="0" />
        <div class="clinic-form-grid">
            <div class="clinic-field">
                <asp:Label ID="lblFullName" runat="server" AssociatedControlID="txtFullName" Text="Họ tên" CssClass="form-label" />
                <asp:TextBox ID="txtFullName" runat="server" MaxLength="100" CssClass="form-control" />
                <asp:RequiredFieldValidator ID="rfvFullName" runat="server" ControlToValidate="txtFullName" ErrorMessage="Hãy nhập họ tên." CssClass="text-danger" ValidationGroup="doctor" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblEmail" runat="server" AssociatedControlID="txtEmail" Text="Email" CssClass="form-label" />
                <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" CssClass="form-control" />
                <asp:RequiredFieldValidator ID="rfvEmail" runat="server" ControlToValidate="txtEmail" ErrorMessage="Hãy nhập email." CssClass="text-danger" ValidationGroup="doctor" />
                <asp:RegularExpressionValidator ID="revEmail" runat="server" ControlToValidate="txtEmail" ValidationExpression="^[^\s@]+@[^\s@]+\.[^\s@]+$" ErrorMessage="Email không hợp lệ." CssClass="text-danger" ValidationGroup="doctor" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblTempPassword" runat="server" AssociatedControlID="txtTempPassword" Text="Mật khẩu tạm (ít nhất 8 ký tự)" CssClass="form-label" />
                <asp:TextBox ID="txtTempPassword" runat="server" TextMode="Password" MaxLength="100" CssClass="form-control" />
                <asp:RequiredFieldValidator ID="rfvTempPassword" runat="server" ControlToValidate="txtTempPassword" ErrorMessage="Hãy nhập mật khẩu tạm." CssClass="text-danger" ValidationGroup="doctor" />
                <asp:RegularExpressionValidator ID="revTempPassword" runat="server" ControlToValidate="txtTempPassword" ValidationExpression="^.{8,100}$" ErrorMessage="Mật khẩu phải có ít nhất 8 ký tự." CssClass="text-danger" ValidationGroup="doctor" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblDepartment" runat="server" AssociatedControlID="ddlDepartment" Text="Khoa" CssClass="form-label" />
                <asp:DropDownList ID="ddlDepartment" runat="server" CssClass="form-select" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblSpecialty" runat="server" AssociatedControlID="txtSpecialty" Text="Chuyên khoa" CssClass="form-label" />
                <asp:TextBox ID="txtSpecialty" runat="server" MaxLength="100" CssClass="form-control" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblLicense" runat="server" AssociatedControlID="txtLicense" Text="Số chứng chỉ" CssClass="form-label" />
                <asp:TextBox ID="txtLicense" runat="server" MaxLength="30" CssClass="form-control" />
            </div>
            <div class="clinic-field">
                <asp:Label ID="lblAvatar" runat="server" AssociatedControlID="fuAvatar" Text="Ảnh đại diện (JPG/PNG, tối đa 2 MB)" CssClass="form-label" />
                <asp:FileUpload ID="fuAvatar" runat="server" CssClass="form-control" accept=".jpg,.jpeg,.png,image/jpeg,image/png" onchange="previewDoctorAvatar(this)" />
            </div>
            <div class="clinic-field">
                <asp:Image ID="imgAvatarPreview" runat="server" CssClass="img-thumbnail" Style="display:none;max-height:160px" AlternateText="Ảnh đại diện xem trước" />
            </div>
        </div>
        <asp:ValidationSummary ID="vsDoctor" runat="server" ValidationGroup="doctor" CssClass="alert alert-danger mt-3" />
        <div class="clinic-form-actions">
            <asp:Button ID="btnSaveDoctor" runat="server" Text="Lưu bác sĩ" CssClass="btn btn-primary" ValidationGroup="doctor" OnClick="btnSaveDoctor_Click" />
            <asp:Button ID="btnClear" runat="server" Text="Làm mới" CssClass="btn btn-outline-primary" CausesValidation="false" OnClick="btnClear_Click" />
        </div>
    </div>
</asp:Content>
