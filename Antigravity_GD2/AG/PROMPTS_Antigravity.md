# Prompt dán vào Antigravity (mỗi phiếu = 1 hội thoại/agent mới)

Quy ước: `Txx_FILE` thay bằng tên file phiếu trong `docs/GD2/`.

## Prompt mẫu (dán nguyên, chỉ đổi tên phiếu)
```
Thực hiện phiếu docs/GD2/Txx_FILE.md cho dự án Web Forms trong WebsiteYTe/WebsiteYTe.
Tuân thủ AGENTS.md (đã nạp) và docs/QUY_UOC_CODE_ASPX_THEO_CO.md, docs/Dacta_NghiepVu_BTL_v2.md.
Bước 1: đọc code nền và phiếu, trình kế hoạch (file tạo/sửa, BR phủ, giả định) rồi chờ tôi duyệt.
Bước 2: sau khi tôi duyệt mới code. Chỉ làm đúng phạm vi phiếu, không sửa Models/, Web.config, script.sql, Code/ (trừ khi phiếu cho phép).
Bước 3: tự rà checklist trong AGENTS.md, thử build nếu được, rồi gửi BÁO CÁO CUỐI đúng mẫu (file tạo/sửa, BR đã phủ, giả định, bước test thủ công, YÊU CẦU THAY ĐỔI).
```

## Phiếu và lệnh cụ thể
| Thứ tự | Phiếu | Ghi chú |
|---|---|---|
| 1 | `T00_UCStatusBadge.md` | Một mình, xong mới đi tiếp |
| 2 | `T01_FrmBookAppointment.md` + `T03_FrmRecord.md` | Chạy song song được; T03 yêu cầu làm **đợt A trước, đợt B sau** trong cùng hội thoại |
| 3 | `T02_FrmDoctorAppointments.md`, `T04_TrangBenhNhan.md` | |
| 4 | `T05`, `T06`, `T07`, `T08` | T07 là phần dễ bỏ nếu trễ |

Prompt riêng cho T03 (thêm vào cuối prompt mẫu):
```
Làm theo 2 đợt: hoàn thành đợt A và dừng để tôi test, rồi mới làm đợt B.
```

## Prompt sửa lỗi (khi tôi gửi danh sách lỗi sau review)
```
Sửa các lỗi sau trong phạm vi phiếu Txx, không làm gì thêm. Với mỗi lỗi, nêu file đã sửa và lý do:
<dán nguyên danh sách lỗi tôi trả>
Sau đó chạy lại checklist trong AGENTS.md và gửi báo cáo ngắn.
```

## Prompt khi build lỗi (dán thông báo lỗi của Visual Studio)
```
Build lỗi. Sửa tối thiểu để biên dịch, đừng đổi hành vi. Kiểm tra trước: tên control ↔ .designer.cs, using, namespace, csproj đã có file mới chưa.
<dán lỗi>
```
