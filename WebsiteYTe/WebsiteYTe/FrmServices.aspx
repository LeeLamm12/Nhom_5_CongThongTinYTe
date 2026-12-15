<%@ Page Title="Dịch vụ" Language="C#" MasterPageFile="~/MPMain.Master" AutoEventWireup="true" CodeBehind="FrmServices.aspx.cs" Inherits="WebsiteYTe.FrmServices" %>
<asp:Content ID="Content1" ContentPlaceHolderID="head" runat="server"></asp:Content>
<asp:Content ID="Content2" ContentPlaceHolderID="MainContent" runat="server">
<h1>Dịch vụ phòng khám</h1>
<asp:Label ID="lblEmpty" runat="server" Visible="false" Text="Hiện chưa có dịch vụ được công bố." CssClass="clinic-empty" />

<asp:PlaceHolder ID="phServices" runat="server">
<div class="sv-toolbar">
    <div class="sv-search">
        <span class="ic ic-search" aria-hidden="true"></span>
        <input type="search" id="svSearch" class="form-control" placeholder="Tìm dịch vụ..." autocomplete="off" aria-label="Tìm dịch vụ" />
    </div>
    <div class="sv-chips">
        <button type="button" class="sv-chip is-active" data-cat="">Tất cả <em><%= TotalCount %></em></button>
        <asp:Repeater ID="rptChips" runat="server">
            <ItemTemplate><button type="button" class="sv-chip" data-cat='<%#: Eval("Category") %>'><%#: Eval("Category") %> <em><%# Eval("Count") %></em></button></ItemTemplate>
        </asp:Repeater>
    </div>
</div>

<asp:Repeater ID="rptCategories" runat="server">
    <ItemTemplate>
        <section class="sv-group" data-cat='<%#: Eval("Category") %>'>
            <h2 class="sv-group-title"><span class="ic-circle" style="--cs:36px"><span class="ic ic-stethoscope" aria-hidden="true"></span></span><%#: Eval("Category") %><small><%# Eval("Count") %> dịch vụ</small></h2>
            <div class="clinic-service-grid">
                <asp:Repeater ID="rptServices" runat="server" DataSource='<%# Eval("Items") %>'>
                    <ItemTemplate>
                        <article class="card clinic-service sv-item">
                            <h3><%#: Eval("Name") %></h3>
                            <p><%#: Eval("Description") %></p>
                            <div class="clinic-price"><%#: Eval("Price", "{0:N0}") %> ₫</div>
                        </article>
                    </ItemTemplate>
                </asp:Repeater>
            </div>
        </section>
    </ItemTemplate>
</asp:Repeater>
<p id="svNone" class="clinic-empty" hidden>Không tìm thấy dịch vụ phù hợp.</p>
</asp:PlaceHolder>

<script>
    // Lọc theo loại và tìm theo tên ngay trên trình duyệt (không gửi lại trang).
    (function () {
        var box = document.getElementById('svSearch');
        if (!box) return;
        var chips = document.querySelectorAll('.sv-chip');
        var groups = document.querySelectorAll('.sv-group');
        var none = document.getElementById('svNone');
        var cat = '';
        function norm(s) {
            return (s || '').toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/g, 'd');
        }
        function apply() {
            var q = norm(box.value.trim()), shown = 0;
            for (var g = 0; g < groups.length; g++) {
                var grp = groups[g], inCat = !cat || grp.getAttribute('data-cat') === cat, any = 0;
                var items = grp.querySelectorAll('.sv-item');
                for (var i = 0; i < items.length; i++) {
                    var ok = inCat && (!q || norm(items[i].textContent).indexOf(q) !== -1);
                    items[i].hidden = !ok;
                    if (ok) any++;
                }
                grp.hidden = any === 0;
                shown += any;
            }
            none.hidden = shown !== 0;
        }
        for (var c = 0; c < chips.length; c++) {
            chips[c].addEventListener('click', function () {
                for (var k = 0; k < chips.length; k++) chips[k].classList.remove('is-active');
                this.classList.add('is-active');
                cat = this.getAttribute('data-cat') || '';
                apply();
            });
        }
        box.addEventListener('input', apply);
        box.addEventListener('keydown', function (e) { if (e.key === 'Enter') e.preventDefault(); });
    })();
</script>
</asp:Content>
