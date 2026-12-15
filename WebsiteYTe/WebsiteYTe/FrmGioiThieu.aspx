<%@ Page Title="Giới thiệu" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmGioiThieu.aspx.cs" Inherits="WebsiteYTe.FrmGioiThieu" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<%-- Trang tĩnh: không có server control nào ngoài khung. Ảnh nằm ở Content/images. --%>
<section class="pg-hero">
    <div class="pg-hero-text">
        <span class="pg-eyebrow"><span class="ic-circle" style="--cs:30px"><span class="ic ic-heart-pulse" aria-hidden="true"></span></span>Giới thiệu phòng khám</span>
        <h1>Chăm sóc sức khỏe<br />bằng <span>sự tận tâm</span></h1>
        <p>Đồng hành cùng người bệnh trong hành trình chăm sóc và bảo vệ sức khỏe.</p>
        <a class="btn btn-primary btn-lg" href="FrmServices.aspx">Tìm hiểu dịch vụ <span class="ic ic-arrow-right" aria-hidden="true"></span></a>
    </div>
    <div class="pg-hero-media">
        <img src="<%: ResolveUrl("~/Content/images/gioi-thieu-hero.jpg") %>" width="592" height="278" alt="Quầy lễ tân của phòng khám hiện đại, sáng sủa" />
    </div>
</section>

<div class="gt-quick-grid">
    <a class="pg-tile gt-quick" href="FrmDoctorList.aspx">
        <span class="ic-circle"><span class="ic ic-heart" aria-hidden="true"></span></span>
        <div class="gt-quick-body"><h2>Chăm sóc tận tâm</h2><p>Đặt người bệnh làm trung tâm.</p></div>
        <span class="ic-circle gt-quick-go"><span class="ic ic-arrow-right" aria-hidden="true"></span></span>
    </a>
    <a class="pg-tile gt-quick" href="FrmDoctorList.aspx">
        <span class="ic-circle"><span class="ic ic-calendar" aria-hidden="true"></span></span>
        <div class="gt-quick-body"><h2>Đặt lịch trực tuyến</h2><p>Chủ động lựa chọn lịch khám.</p></div>
        <span class="ic-circle gt-quick-go"><span class="ic ic-arrow-right" aria-hidden="true"></span></span>
    </a>
</div>

<h2 class="pg-title">Giá trị cốt lõi<span class="pg-title-line"></span><span class="pg-title-deco" aria-hidden="true"></span></h2>
<div class="gt-values">
    <article class="pg-tile gt-value">
        <span class="ic-circle"><span class="ic ic-shield-check" aria-hidden="true"></span></span>
        <div class="gt-value-body"><h3>Uy tín</h3><p>Chất lượng là danh dự.</p></div>
    </article>
    <article class="pg-tile gt-value">
        <span class="ic-circle"><span class="ic ic-heart-pulse" aria-hidden="true"></span></span>
        <div class="gt-value-body"><h3>Tận tâm</h3><p>Vì sức khỏe của bạn.</p></div>
    </article>
    <article class="pg-tile gt-value">
        <span class="ic-circle"><span class="ic ic-cpu" aria-hidden="true"></span></span>
        <div class="gt-value-body"><h3>Công nghệ</h3><p>Hỗ trợ chẩn đoán hiện đại.</p></div>
    </article>
</div>

<h2 class="pg-title">Quy trình khám bệnh<span class="pg-title-line"></span><a class="pg-pill-link" href="FrmDoctorList.aspx">Xem chi tiết <span class="ic ic-arrow-right" aria-hidden="true"></span></a></h2>
<ol class="pg-tile gt-steps">
    <li class="gt-step"><span class="ic-circle"><span class="ic ic-search" aria-hidden="true"></span></span><strong>1. Tra cứu bác sĩ</strong></li>
    <li class="gt-step"><span class="ic-circle"><span class="ic ic-stethoscope" aria-hidden="true"></span></span><strong>2. Chọn dịch vụ</strong></li>
    <li class="gt-step"><span class="ic-circle"><span class="ic ic-calendar" aria-hidden="true"></span></span><strong>3. Đặt lịch khám</strong></li>
    <li class="gt-step"><span class="ic-circle"><span class="ic ic-clipboard-check" aria-hidden="true"></span></span><strong>4. Theo dõi hồ sơ</strong></li>
</ol>

<section class="pg-banner gt-team">
    <div class="gt-team-text">
        <h2>Sức khỏe của bạn là ưu tiên của chúng tôi</h2>
        <p>Khám phá đội ngũ bác sĩ và các dịch vụ chăm sóc sức khỏe.</p>
        <a class="btn btn-primary" href="FrmDoctorList.aspx">Khám phá ngay <span class="ic ic-arrow-right" aria-hidden="true"></span></a>
    </div>
    <div class="gt-team-media">
        <img src="<%: ResolveUrl("~/Content/images/gioi-thieu-doi-ngu.jpg") %>" width="552" height="140" alt="Đội ngũ bác sĩ mặc áo blouse trắng" />
    </div>
</section>
</asp:Content>
