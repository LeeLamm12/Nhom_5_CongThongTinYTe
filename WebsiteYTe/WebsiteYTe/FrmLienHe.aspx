<%@ Page Title="Liên hệ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmLienHe.aspx.cs" Inherits="WebsiteYTe.FrmLienHe" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<%-- Trang tĩnh: không có server control, không có form gửi tin. Dữ liệu địa chỉ / điện thoại / giờ làm việc giữ nguyên từ bản cũ. --%>
<section class="pg-hero">
    <div class="pg-hero-text">
        <span class="pg-eyebrow"><span class="ic-circle" style="--cs:30px"><span class="ic ic-headset" aria-hidden="true"></span></span>Liên hệ</span>
        <h1>Chúng tôi luôn sẵn sàng<br />hỗ trợ <span>bạn!</span></h1>
        <p>Hãy liên hệ với chúng tôi để được tư vấn, giải đáp thắc mắc hoặc tìm đường đến phòng khám.</p>
        <a class="btn btn-primary btn-lg" href="FrmServices.aspx">Khám phá dịch vụ <span class="ic ic-arrow-right" aria-hidden="true"></span></a>
    </div>
    <div class="pg-hero-media">
        <img src="<%: ResolveUrl("~/Content/images/lien-he-hero.jpg") %>" width="562" height="232" alt="Quầy lễ tân phòng khám hiện đại" />
    </div>
</section>

<div class="lh-info-grid">
    <article class="pg-tile lh-info">
        <span class="ic-circle"><span class="ic ic-map-pin" aria-hidden="true"></span></span>
        <div>
            <h2>Địa chỉ</h2>
            <address><strong>Phòng khám Y tế</strong><br />123 Đường Sức Khỏe, Quận 1, TP. Hồ Chí Minh</address>
            <a href="https://www.google.com/maps/search/?api=1&amp;query=123+%C4%90%C6%B0%E1%BB%9Dng+S%E1%BB%A9c+Kh%E1%BB%8Fe%2C+Qu%E1%BA%ADn+1%2C+TP.+H%E1%BB%93+Ch%C3%AD+Minh" target="_blank" rel="noopener noreferrer">Xem bản đồ <span class="ic ic-arrow-right" aria-hidden="true"></span></a>
        </div>
    </article>
    <article class="pg-tile lh-info">
        <span class="ic-circle"><span class="ic ic-phone" aria-hidden="true"></span></span>
        <div>
            <h2>Điện thoại</h2>
            <p>(028) 1234 5678</p>
        </div>
    </article>
    <article class="pg-tile lh-info">
        <span class="ic-circle"><span class="ic ic-clock" aria-hidden="true"></span></span>
        <div>
            <h2>Giờ làm việc</h2>
            <p>Thứ Hai – Thứ Bảy<br />08:00–11:30 và 13:30–16:30</p>
        </div>
    </article>
</div>

<div class="lh-main">
    <section class="pg-tile lh-panel">
        <h2 class="pg-title">Vị trí phòng khám<span class="pg-title-line"></span></h2>
        <iframe class="lh-map" title="Bản đồ vị trí phòng khám" loading="lazy" referrerpolicy="no-referrer-when-downgrade"
            src="https://www.google.com/maps?q=123+%C4%90%C6%B0%E1%BB%9Dng+S%E1%BB%A9c+Kh%E1%BB%8Fe%2C+Qu%E1%BA%ADn+1%2C+TP.+H%E1%BB%93+Ch%C3%AD+Minh&amp;hl=vi&amp;z=16&amp;output=embed"></iframe>
        <div class="lh-map-action">
            <a class="btn btn-primary" href="https://www.google.com/maps/dir/?api=1&amp;destination=123+%C4%90%C6%B0%E1%BB%9Dng+S%E1%BB%A9c+Kh%E1%BB%8Fe%2C+Qu%E1%BA%ADn+1%2C+TP.+H%E1%BB%93+Ch%C3%AD+Minh" target="_blank" rel="noopener noreferrer"><span class="ic ic-map-pin" aria-hidden="true"></span> Xem đường đi trên Google Maps</a>
        </div>
    </section>

    <section class="pg-tile lh-panel">
        <h2 class="pg-title">Thông tin liên hệ thêm<span class="pg-title-line"></span></h2>
        <ul class="lh-rows">
            <li class="lh-row">
                <span class="ic-circle"><span class="ic ic-building" aria-hidden="true"></span></span>
                <div><strong>Phòng khám Y tế</strong><span>123 Đường Sức Khỏe, Quận 1, TP. Hồ Chí Minh</span></div>
            </li>
            <li class="lh-row">
                <span class="ic-circle"><span class="ic ic-phone" aria-hidden="true"></span></span>
                <div><strong>Điện thoại</strong><span>(028) 1234 5678</span></div>
            </li>
            <li class="lh-row">
                <span class="ic-circle"><span class="ic ic-clock" aria-hidden="true"></span></span>
                <div><strong>Giờ làm việc</strong><span>08:00–11:30 và 13:30–16:30</span></div>
            </li>
            <li class="lh-row">
                <span class="ic-circle"><span class="ic ic-calendar" aria-hidden="true"></span></span>
                <div><strong>Ngày nghỉ</strong><span>Chủ nhật</span></div>
            </li>
        </ul>
        <div class="lh-help">
            <span class="ic-circle"><span class="ic ic-headset" aria-hidden="true"></span></span>
            <div><strong>Cần hỗ trợ thêm?</strong><span>Liên hệ với chúng tôi qua tổng đài hoặc đến trực tiếp phòng khám để được hỗ trợ tốt nhất.</span></div>
        </div>
    </section>
</div>

<section class="pg-banner lh-banner">
    <span class="ic-circle"><span class="ic ic-shield-check" aria-hidden="true"></span></span>
    <div>
        <h2>Sức khỏe của bạn là ưu tiên của chúng tôi</h2>
        <p>Chúng tôi luôn nỗ lực mang đến dịch vụ y tế chất lượng và tận tâm nhất.</p>
    </div>
    <a class="btn btn-primary" href="FrmServices.aspx">Khám phá dịch vụ <span class="ic ic-arrow-right" aria-hidden="true"></span></a>
</section>
</asp:Content>
