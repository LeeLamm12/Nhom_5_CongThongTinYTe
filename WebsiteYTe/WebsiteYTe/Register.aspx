<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Register.aspx.cs" Inherits="WebsiteYTe.Register" %>
<!DOCTYPE html>
<html lang="vi">
<head runat="server">
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>Đăng ký - Phòng khám Y tế</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet" />
    <link href="~/Content/site.css?v=13" rel="stylesheet" runat="server" />
</head>
<body class="clinic-login-page">
<%-- Trang độc lập, không dùng MPMain.Master. Dùng lại class clinic-login-* của Login.aspx. ID control giữ nguyên cho Register.aspx.cs. --%>
<form id="form1" runat="server" defaultbutton="btnRegister">

    <header class="clinic-login-top">
        <div class="clinic-login-brand">
            <svg width="44" height="44" viewBox="0 0 32 32" aria-hidden="true"><path fill="#2563EB" d="M12 2h8a2 2 0 0 1 2 2v6h6a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-6v6a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v-6H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h6V4a2 2 0 0 1 2-2z"/><path d="M5 16h6l2-3.5 3 7 2-3.5h9" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
            <span class="clinic-login-brand-name">Cổng thông tin y tế</span>
            <i class="clinic-login-sep"></i>
            <span class="clinic-login-brand-sub">Chẩn đoán hình ảnh AI</span>
        </div>
        <a class="clinic-login-home" href="Default.aspx">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 11l9-8 9 8"/><path d="M5 10v10h14V10"/></svg>
            Quay về trang chủ
        </a>
    </header>

    <main class="clinic-login-main">
        <section class="clinic-login-hero">
            <span class="clinic-login-pill">
                <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg>
                Phòng khám Y tế
            </span>
            <h1>Tạo tài khoản <span>bệnh nhân</span></h1>
            <p class="clinic-login-lead">Đăng ký để đặt lịch khám và xem thông tin bệnh án trực tuyến.</p>
            <ul class="clinic-login-points">
                <li><i class="clinic-login-ico"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg></i>Chọn bác sĩ, dịch vụ và khung giờ phù hợp</li>
                <li><i class="clinic-login-ico"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg></i>Theo dõi lịch khám và bệnh án của bạn</li>
            </ul>
        </section>

        <section class="clinic-login-card">
            <div class="clinic-login-card-head">
                <svg width="52" height="52" viewBox="0 0 32 32" aria-hidden="true"><path fill="#2563EB" d="M12 2h8a2 2 0 0 1 2 2v6h6a2 2 0 0 1 2 2v8a2 2 0 0 1-2 2h-6v6a2 2 0 0 1-2 2h-8a2 2 0 0 1-2-2v-6H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h6V4a2 2 0 0 1 2-2z"/><path d="M5 16h6l2-3.5 3 7 2-3.5h9" fill="none" stroke="#fff" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
                <div>
                    <h2>Đăng ký</h2>
                    <p>Điền thông tin bên dưới để tạo tài khoản.</p>
                </div>
            </div>

            <asp:Label ID="lblMsg" runat="server" CssClass="clinic-alert-error" role="alert" />

            <div class="clinic-login-field">
                <asp:Label runat="server" AssociatedControlID="txtHoTen" Text="Họ tên" CssClass="form-label" />
                <div class="clinic-login-input">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/></svg>
                    <asp:TextBox ID="txtHoTen" runat="server" MaxLength="100" CssClass="form-control" placeholder="Nguyễn Văn A" autocomplete="name" />
                </div>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtHoTen" ErrorMessage="Nhập họ tên" CssClass="text-danger" Display="Dynamic" />
            </div>

            <div class="clinic-login-field">
                <asp:Label runat="server" AssociatedControlID="txtEmail" Text="Email" CssClass="form-label" />
                <div class="clinic-login-input">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="5" width="18" height="14" rx="2"/><path d="m3 7 9 6 9-6"/></svg>
                    <asp:TextBox ID="txtEmail" runat="server" MaxLength="100" CssClass="form-control" placeholder="ten@email.com" autocomplete="email" />
                </div>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtEmail" ErrorMessage="Nhập email" CssClass="text-danger" Display="Dynamic" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtEmail" ValidationExpression="^\s*[^@\s]+@[^@\s]+\.[^@\s]+\s*$" ErrorMessage="Email không hợp lệ" CssClass="text-danger" Display="Dynamic" />
            </div>

            <div class="clinic-login-field">
                <asp:Label runat="server" AssociatedControlID="txtMK" Text="Mật khẩu" CssClass="form-label" />
                <div class="clinic-login-input">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
                    <asp:TextBox ID="txtMK" runat="server" TextMode="Password" CssClass="form-control" placeholder="Từ 6 ký tự" autocomplete="new-password" />
                    <button type="button" class="clinic-login-eye" onclick="clinicTogglePassword(this)" aria-label="Hiện mật khẩu">
                        <svg class="eye-on" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        <svg class="eye-off" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 3l18 18"/><path d="M10.6 5.1A10 10 0 0 1 12 5c6.5 0 10 7 10 7a17 17 0 0 1-3.2 4.2M6.6 6.6A17 17 0 0 0 2 12s3.5 7 10 7a9.7 9.7 0 0 0 4.4-1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg>
                    </button>
                </div>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtMK" ErrorMessage="Nhập mật khẩu" CssClass="text-danger" Display="Dynamic" />
                <asp:RegularExpressionValidator runat="server" ControlToValidate="txtMK" ValidationExpression="^.{6,}$" ErrorMessage="Mật khẩu từ 6 ký tự" CssClass="text-danger" Display="Dynamic" />
            </div>

            <div class="clinic-login-field">
                <asp:Label runat="server" AssociatedControlID="txtConfirm" Text="Nhập lại mật khẩu" CssClass="form-label" />
                <div class="clinic-login-input">
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="4" y="11" width="16" height="10" rx="2"/><path d="M8 11V7a4 4 0 0 1 8 0v4"/></svg>
                    <asp:TextBox ID="txtConfirm" runat="server" TextMode="Password" CssClass="form-control" placeholder="Nhập lại mật khẩu" autocomplete="new-password" />
                    <button type="button" class="clinic-login-eye" onclick="clinicTogglePassword(this)" aria-label="Hiện mật khẩu">
                        <svg class="eye-on" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/></svg>
                        <svg class="eye-off" width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 3l18 18"/><path d="M10.6 5.1A10 10 0 0 1 12 5c6.5 0 10 7 10 7a17 17 0 0 1-3.2 4.2M6.6 6.6A17 17 0 0 0 2 12s3.5 7 10 7a9.7 9.7 0 0 0 4.4-1"/><path d="M9.9 9.9a3 3 0 0 0 4.2 4.2"/></svg>
                    </button>
                </div>
                <asp:RequiredFieldValidator runat="server" ControlToValidate="txtConfirm" ErrorMessage="Nhập lại mật khẩu" CssClass="text-danger" Display="Dynamic" />
                <asp:CompareValidator runat="server" ControlToValidate="txtConfirm" ControlToCompare="txtMK" ErrorMessage="Mật khẩu nhập lại không khớp" CssClass="text-danger" Display="Dynamic" />
            </div>

            <asp:Button ID="btnRegister" runat="server" Text="Đăng ký" CssClass="btn btn-primary" OnClick="btnRegister_Click" />

            <div class="clinic-login-or"><span>Hoặc</span></div>
            <p class="clinic-login-alt">Đã có tài khoản? <a href="Login.aspx">Đăng nhập</a></p>
        </section>
    </main>

    <footer class="clinic-login-foot">
        <span>© 2026 Cổng thông tin y tế &amp; Hỗ trợ chẩn đoán hình ảnh AI. Tất cả quyền được bảo lưu.</span>
        <nav class="clinic-login-foot-links">
            <a href="Default.aspx">Trang chủ</a>
            <a href="Login.aspx">Đăng nhập</a>
        </nav>
    </footer>
</form>
<script>
    // Chỉ đổi kiểu hiển thị ô mật khẩu ở trình duyệt, không gửi giá trị đi đâu.
    // Mỗi nút mắt điều khiển ô mật khẩu nằm cùng khối với nó.
    function clinicTogglePassword(btn) {
        var box = btn.parentNode.querySelector('input');
        var show = box.type === 'password';
        box.type = show ? 'text' : 'password';
        btn.classList.toggle('is-shown', show);
        btn.setAttribute('aria-label', show ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
    }
</script>
    <script>
    // Chỉ cho bấm Đăng ký khi đã nhập đủ các ô.
    (function () {
        var card = document.querySelector('.clinic-login-card');
        if (!card) return;
        var fields = card.querySelectorAll('input.form-control');
        var btn = card.querySelector('.btn-primary');
        if (!btn || !fields.length) return;
        function sync() {
            var ok = true;
            for (var i = 0; i < fields.length; i++) { if (fields[i].value.trim() === '') { ok = false; break; } }
            btn.disabled = !ok;
        }
        for (var i = 0; i < fields.length; i++) fields[i].addEventListener('input', sync);
        sync();
        setInterval(sync, 400);
    })();
    </script>
</body>
</html>
