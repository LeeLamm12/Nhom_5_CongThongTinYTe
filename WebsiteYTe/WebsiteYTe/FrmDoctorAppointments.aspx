<%@ Page Title="Lịch khám của bác sĩ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmDoctorAppointments.aspx.cs" Inherits="WebsiteYTe.FrmDoctorAppointments" %>
<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server">
</asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
    <h1>Lịch khám của tôi</h1>
    <asp:Label ID="lblMsg" runat="server" EnableViewState="false" />

    <div class="clinic-filter clinic-filter-doctor">
        <div class="clinic-field">
            <asp:Label ID="lblSearchCaption" runat="server" AssociatedControlID="txtSearch" CssClass="form-label" Text="Tìm bệnh nhân" />
            <asp:TextBox ID="txtSearch" runat="server" CssClass="form-control" MaxLength="100" placeholder="Tìm theo tên bệnh nhân" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblDateCaption" runat="server" AssociatedControlID="txtDate" CssClass="form-label" Text="Ngày khám" />
            <asp:TextBox ID="txtDate" runat="server" TextMode="Date" CssClass="form-control" />
        </div>
        <div class="clinic-field">
            <asp:Label ID="lblStatusCaption" runat="server" AssociatedControlID="ddlStatus" CssClass="form-label" Text="Trạng thái" />
            <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select" />
        </div>
        <div class="clinic-field clinic-filter-submit">
            <asp:Button ID="btnFilter" runat="server" Text="Lọc" CssClass="btn btn-primary" CausesValidation="false" OnClick="btnFilter_Click" />
        </div>
    </div>

    <div class="clinic-table-wrap">
        <asp:GridView ID="gvAppointments" runat="server" AutoGenerateColumns="false" AllowPaging="true" PageSize="10" AllowSorting="true" DataKeyNames="AppointmentId" GridLines="None" CssClass="table table-hover align-middle clinic-appt" OnPageIndexChanging="gvAppointments_PageIndexChanging" OnSorting="gvAppointments_Sorting" OnRowCommand="gvAppointments_RowCommand" EmptyDataText="Chưa có lịch khám phù hợp.">
            <Columns>
                <asp:TemplateField HeaderText="Thời gian khám" SortExpression="ScheduledAt"><ItemTemplate><div class="clinic-dt"><strong><%#: Eval("ScheduledAt", "{0:dd/MM/yyyy}") %></strong><span><%#: Eval("ScheduledAt", "{0:HH:mm}") %></span></div></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Bệnh nhân" SortExpression="PatientName"><ItemTemplate><div class="clinic-name"><%#: Eval("PatientName") %></div></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Dịch vụ"><ItemTemplate><%#: Eval("ServiceName") %></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Trạng thái" SortExpression="Status"><ItemTemplate><uc:StatusBadge ID="ucStatus" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Lý do khám"><ItemTemplate><div class="clinic-clamp" title='<%#: Eval("Notes") %>'><%#: string.IsNullOrWhiteSpace(Convert.ToString(Eval("Notes"))) ? "—" : Convert.ToString(Eval("Notes")) %></div></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Lý do hủy"><ItemTemplate><div class="clinic-clamp" title='<%#: Eval("CancelReason") %>'><%#: string.IsNullOrWhiteSpace(Convert.ToString(Eval("CancelReason"))) ? "—" : Convert.ToString(Eval("CancelReason")) %></div></ItemTemplate></asp:TemplateField>
                <asp:TemplateField HeaderText="Thao tác">
                    <ItemTemplate>
                        <div class="clinic-actions" data-time='<%#: Eval("ScheduledAt", "{0:dd/MM/yyyy HH:mm}") %>' data-who='<%#: Eval("PatientName") %>' data-service='<%#: Eval("ServiceName") %>'>
                            <asp:LinkButton ID="btnConfirm" runat="server" CssClass="ic-btn ic-btn-confirm" ToolTip="Xác nhận lịch khám" CommandName="Confirm" CommandArgument='<%# Eval("AppointmentId") %>' Visible='<%# CanConfirm(Eval("Status")) %>' CausesValidation="false"><span class="ic ic-check" aria-hidden="true"></span><span class="visually-hidden">Xác nhận lịch khám</span></asp:LinkButton>
                            <asp:LinkButton ID="btnComplete" runat="server" CssClass="ic-btn ic-btn-confirm" ToolTip="Hoàn tất lịch khám" CommandName="Complete" CommandArgument='<%# Eval("AppointmentId") %>' Visible='<%# CanComplete(Eval("Status")) %>' CausesValidation="false"><span class="ic ic-check-check" aria-hidden="true"></span><span class="visually-hidden">Hoàn tất lịch khám</span></asp:LinkButton>
                            <asp:HyperLink ID="hplRecord" runat="server" CssClass="ic-btn" ToolTip="Xem chi tiết lịch khám và bệnh án" NavigateUrl='<%# "~/FrmRecord.aspx?appointmentId=" + Eval("AppointmentId") %>' Visible='<%# CanOpenRecord(Eval("Status")) %>'><span class="ic ic-eye" aria-hidden="true"></span><span class="visually-hidden">Xem chi tiết lịch khám và bệnh án</span></asp:HyperLink>
                            <asp:LinkButton ID="btnCancel" runat="server" CssClass="ic-btn ic-btn-danger" ToolTip="Hủy lịch khám" CommandName="CancelAppointment" CommandArgument='<%# Eval("AppointmentId") %>' Visible='<%# CanCancel(Eval("Status"), Eval("HasMedicalRecord")) %>' ValidationGroup="cancel" OnClientClick="return clinicCancelGate(this);"><span class="ic ic-x" aria-hidden="true"></span><span class="visually-hidden">Hủy lịch khám</span></asp:LinkButton>
                        </div>
                    </ItemTemplate>
                </asp:TemplateField>
            </Columns>
            <PagerSettings Mode="NumericFirstLast" />
            <PagerStyle CssClass="clinic-grid-pager" />
        </asp:GridView>
    </div>

<dialog id="dlgCancel" class="clinic-dialog" aria-labelledby="dlgCancelTitle">
    <div class="clinic-dialog-head">
        <h2 id="dlgCancelTitle">Hủy lịch khám</h2>
        <button type="button" class="ic-btn ic-btn-ghost" data-close title="Đóng"><span class="ic ic-x" aria-hidden="true"></span><span class="visually-hidden">Đóng</span></button>
    </div>
    <div class="clinic-dialog-body">
        <dl class="clinic-dialog-info">
            <dt>Thời gian</dt><dd id="dlgCancelTime"></dd>
            <dt>Bệnh nhân</dt><dd id="dlgCancelWho"></dd>
            <dt>Dịch vụ</dt><dd id="dlgCancelService"></dd>
        </dl>
        <div class="clinic-field">
            <asp:Label ID="lblCancelCaption" runat="server" AssociatedControlID="txtCancelReason" Text="Lý do hủy lịch" CssClass="form-label" />
            <asp:TextBox ID="txtCancelReason" runat="server" CssClass="form-control" MaxLength="300" placeholder="Nhập lý do hủy lịch" />
            <asp:RequiredFieldValidator ID="rfvCancelReason" runat="server" ControlToValidate="txtCancelReason" ErrorMessage="Hãy nhập lý do hủy lịch." Text="Hãy nhập lý do hủy lịch." CssClass="text-danger" Display="Dynamic" ValidationGroup="cancel" />
            <div class="clinic-hint">Bắt buộc nhập lý do thì mới hủy được lịch này.</div>
        </div>
    </div>
    <div class="clinic-dialog-actions">
        <button type="button" class="btn btn-outline-secondary" data-close>Đóng</button>
        <button type="button" id="dlgCancelOk" class="btn btn-danger" disabled>Xác nhận hủy lịch</button>
    </div>
</dialog>

<script>
    // Bấm biểu tượng Hủy: mở hộp thoại nhập lý do; xác nhận thì mới gửi lệnh hủy của dòng tương ứng.
    (function () {
        window.clinicCancelGate = function () { return true; };   // dự phòng nếu trình duyệt không hỗ trợ <dialog>
        var dlg = document.getElementById('dlgCancel');
        if (!dlg || typeof dlg.showModal !== 'function') return;
        var REQUIRE = true;
        var txt = dlg.querySelector('.form-control');
        var ok = document.getElementById('dlgCancelOk');
        var pending = null, passed = false;
        function sync() { ok.disabled = REQUIRE && txt.value.trim() === ''; }
        function fill(id, v) { document.getElementById(id).textContent = v || '\u2014'; }
        window.clinicCancelGate = function (btn) {
            if (passed) { passed = false; return true; }
            var box = btn.closest('.clinic-actions');
            pending = btn;
            fill('dlgCancelTime', box && box.getAttribute('data-time'));
            fill('dlgCancelWho', box && box.getAttribute('data-who'));
            fill('dlgCancelService', box && box.getAttribute('data-service'));
            txt.value = '';
            sync();
            dlg.showModal();
            txt.focus();
            return false;
        };
        txt.addEventListener('input', sync);
        txt.addEventListener('keydown', function (e) {
            if (e.key === 'Enter') { e.preventDefault(); if (!ok.disabled) ok.click(); }
        });
        ok.addEventListener('click', function () {
            if (ok.disabled || !pending) return;
            var b = pending;
            passed = true;
            dlg.close();
            b.click();
        });
        dlg.addEventListener('click', function (e) { if (e.target === dlg) dlg.close(); });
        var closers = dlg.querySelectorAll('[data-close]');
        for (var i = 0; i < closers.length; i++) closers[i].addEventListener('click', function () { dlg.close(); });
    })();
</script>
</asp:Content>
