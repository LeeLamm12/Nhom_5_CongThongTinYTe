<%@ Page Title="Giới thiệu" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmGioiThieu.aspx.cs" Inherits="WebsiteYTe.FrmGioiThieu" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Giới thiệu phòng khám</h1>
<p class="clinic-page-intro">Phòng khám cung cấp dịch vụ chăm sóc sức khỏe ban đầu và hỗ trợ người bệnh theo dõi lịch khám, hồ sơ y tế trên một cổng thông tin tiện lợi.</p>
<div class="clinic-two-col">
    <article class="card clinic-info-card">
        <div class="clinic-feature-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20.8 4.6a5.5 5.5 0 0 0-7.8 0L12 5.7l-1-1.1a5.5 5.5 0 0 0-7.8 7.8l1 1.1L12 21l7.8-7.5 1-1.1a5.5 5.5 0 0 0 0-7.8z"/></svg></div>
        <h2>Chăm sóc tận tâm</h2>
        <p>Đội ngũ y tế tư vấn, thăm khám và theo dõi hồ sơ theo quy trình rõ ràng.</p>
    </article>
    <article class="card clinic-info-card">
        <div class="clinic-feature-icon"><svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2v4M8 2v4M3 10h18"/></svg></div>
        <h2>Đặt lịch trực tuyến</h2>
        <p>Người bệnh có thể tra cứu bác sĩ, chọn dịch vụ và gửi yêu cầu đặt lịch trực tuyến.</p>
    </article>
</div>
</asp:Content>