<%@ Page Title="Trang chủ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="WebsiteYTe.Default" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<section class="clinic-hero">
    <span class="clinic-eyebrow">Chăm sóc sức khỏe thuận tiện</span>
    <h1>Chào mừng đến với Phòng khám</h1>
    <p>Tra cứu thông tin y tế, tìm hiểu dịch vụ và gửi yêu cầu đặt lịch khám trực tuyến.</p>
    <div class="clinic-hero-actions">
        <a class="btn btn-primary btn-lg" href="FrmDoctorList.aspx">Tìm bác sĩ</a>
        <a class="btn btn-outline-primary btn-lg" href="Login.aspx">Đăng nhập</a>
    </div>
</section>
<div class="clinic-feature-grid">
    <article class="card clinic-feature">
        <div class="clinic-feature-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg></div>
        <h2>Đặt lịch dễ dàng</h2>
        <p>Chọn bác sĩ, dịch vụ và khung giờ phù hợp ngay trên cổng thông tin.</p>
    </article>
    <article class="card clinic-feature">
        <div class="clinic-feature-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M22 12h-4l-3 9L9 3l-3 9H2"/></svg></div>
        <h2>Theo dõi rõ ràng</h2>
        <p>Xem trạng thái lịch khám và thông tin bệnh án trong tài khoản cá nhân.</p>
    </article>
    <article class="card clinic-feature">
        <div class="clinic-feature-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/><path d="m9 12 2 2 4-4"/></svg></div>
        <h2>Thông tin minh bạch</h2>
        <p>Tìm hiểu dịch vụ khám và xem tin tức, thông báo mới của phòng khám.</p>
    </article>
</div>
<section class="clinic-quicklinks">
    <a class="btn btn-outline-secondary" href="FrmServices.aspx">Xem dịch vụ</a>
    <a class="btn btn-outline-secondary" href="FrmNews.aspx">Đọc tin tức</a>
    <a class="btn btn-outline-secondary" href="FrmGioiThieu.aspx">Giới thiệu</a>
    <a class="btn btn-outline-secondary" href="FrmLienHe.aspx">Liên hệ</a>
</section>
</asp:Content>