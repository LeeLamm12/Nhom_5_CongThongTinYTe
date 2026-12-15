<%@ Page Title="Lịch hẹn của tôi" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmMyAppointments.aspx.cs" Inherits="WebsiteYTe.FrmMyAppointments" %>
<%@ Register Src="~/UserControls/UCStatusBadge.ascx" TagPrefix="uc" TagName="StatusBadge" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Lịch hẹn của tôi</h1>
<asp:Label ID="lblMsg" runat="server" EnableViewState="false" />
<div class="card clinic-filter">
    <div class="clinic-field">
        <asp:Label runat="server" AssociatedControlID="ddlStatus" Text="Trạng thái" CssClass="form-label" />
        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="ddlStatus_SelectedIndexChanged" />
    </div>
</div>
<div class="clinic-table-wrap">
<asp:GridView ID="gvAppointments" runat="server" AutoGenerateColumns="false" DataKeyNames="AppointmentId" AllowPaging="true" PageSize="10" GridLines="None" CssClass="table table-hover clinic-appt-my" OnPageIndexChanging="gvAppointments_PageIndexChanging" OnRowCommand="gvAppointments_RowCommand" EmptyDataText="Chưa có lịch hẹn.">
<PagerStyle CssClass="clinic-grid-pager" />
<Columns>
<asp:TemplateField HeaderText="Ngày giờ"><ItemTemplate><div class="clinic-dt"><strong><%#: Eval("ScheduledAt", "{0:dd/MM/yyyy}") %></strong><span><%#: Eval("ScheduledAt", "{0:HH:mm}") %></span></div></ItemTemplate></asp:TemplateField>
<asp:BoundField DataField="DoctorName" HeaderText="Bác sĩ" HtmlEncode="true" />
<asp:BoundField DataField="DepartmentName" HeaderText="Khoa" HtmlEncode="true" />
<asp:BoundField DataField="ServiceName" HeaderText="Dịch vụ" HtmlEncode="true" />
<asp:TemplateField HeaderText="Trạng thái"><ItemTemplate><uc:StatusBadge ID="badgeStatus" runat="server" Status='<%# Eval("Status") %>' /></ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Ghi chú"><ItemTemplate><div class="clinic-clamp" title='<%#: Eval("Notes") %>'><%#: string.IsNullOrWhiteSpace(Convert.ToString(Eval("Notes"))) ? "—" : Convert.ToString(Eval("Notes")) %></div></ItemTemplate></asp:TemplateField>
<asp:TemplateField HeaderText="Thao tác"><ItemTemplate>
    <div class="clinic-actions" data-time='<%#: Eval("ScheduledAt", "{0:dd/MM/yyyy HH:mm}") %>' data-who='<%#: Eval("DoctorName") %>' data-service='<%#: Eval("ServiceName") %>'>
        <asp:LinkButton ID="btnCancel" runat="server" CommandName="CancelAppointment" CommandArgument='<%# Eval("AppointmentId") %>' CssClass="ic-btn ic-btn-danger" ToolTip="Hủy lịch hẹn" CausesValidation="false" OnClientClick="return clinicCancelGate(this);" Visible='<%# Convert.ToBoolean(Eval("CanCancel")) %>'><span class="ic ic-x" aria-hidden="true"></span><span class="visually-hidden">Hủy lịch hẹn</span></asp:LinkButton>
        <asp:HyperLink ID="hplRecord" runat="server" CssClass="ic-btn" ToolTip="Xem bệnh án" NavigateUrl='<%# "FrmMyRecords.aspx?appointmentId=" + Eval("AppointmentId") %>' Visible='<%# Convert.ToBoolean(Eval("IsCompleted")) %>'><span class="ic ic-eye" aria-hidden="true"></span><span class="visually-hidden">Xem bệnh án</span></asp:HyperLink>
    </div>
</ItemTemplate></asp:TemplateField>
</Columns>
</asp:GridView>
</div>

<dialog id="dlgCancel" class="clinic-dialog" aria-labelledby="dlgCancelTitle">
    <div class="clinic-dialog-head">
        <h2 id="dlgCancelTitle">Hủy lịch hẹn</h2>
        <button type="button" class="ic-btn ic-btn-ghost" data-close title="Đóng"><span class="ic ic-x" aria-hidden="true"></span><span class="visually-hidden">Đóng</span></button>
    </div>
    <div class="clinic-dialog-body">
        <dl class="clinic-dialog-info">
            <dt>Thời gian</dt><dd id="dlgCancelTime"></dd>
            <dt>Bác sĩ</dt><dd id="dlgCancelWho"></dd>
            <dt>Dịch vụ</dt><dd id="dlgCancelService"></dd>
        </dl>
        <div class="clinic-field">
            <asp:Label ID="lblReason" runat="server" AssociatedControlID="txtCancelReason" Text="Lý do hủy (không bắt buộc)" CssClass="form-label" />
            <asp:TextBox ID="txtCancelReason" runat="server" MaxLength="300" CssClass="form-control" placeholder="Có thể bỏ trống" />
        </div>
    </div>
    <div class="clinic-dialog-actions">
        <button type="button" class="btn btn-outline-secondary" data-close>Đóng</button>
        <button type="button" id="dlgCancelOk" class="btn btn-danger">Xác nhận hủy lịch</button>
    </div>
</dialog>

<script>
    // Bấm biểu tượng Hủy: mở hộp thoại nhập lý do; xác nhận thì mới gửi lệnh hủy của dòng tương ứng.
    (function () {
        window.clinicCancelGate = function () { return true; };   // dự phòng nếu trình duyệt không hỗ trợ <dialog>
        var dlg = document.getElementById('dlgCancel');
        if (!dlg || typeof dlg.showModal !== 'function') return;
        var REQUIRE = false;
        var txt = dlg.querySelector('.form-control');
        var ok = document.getElementById('dlgCancelOk');
        var pending = null, passed = false;
        function sync() { ok.disabled = REQUIRE && txt.value.trim() === ''; }
        function fill(id, v) { document.getElementById(id).textContent = v || '—'; }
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
