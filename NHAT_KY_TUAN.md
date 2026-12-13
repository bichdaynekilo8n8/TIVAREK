# TIVAREK: nhật ký phát triển Tuần 6–24

Tài liệu lịch sử, không phải hướng dẫn cài bản hiện tại. Xem [MySQL/XAMPP](MYSQL_XAMPP.md) và dùng `KIEM_THU.cmd` để kiểm thử. Một số biên bản cũ ghi việc chưa xác minh; không xem đó là kết quả của bản MySQL.

| Tuần | Nội dung chính |
| --- | --- |
| 6 | Chuyển website sang Spring Boot; giữ giao diện cửa hàng và Maven Wrapper. |
| 7 | Chuẩn bị nền tảng Java, Thymeleaf và mô hình dữ liệu cho website điện tử. |
| 8 | Tích hợp Flyway, tài khoản, phân quyền và API khách hàng trên SQL Server. |
| 9 | Hoàn thiện dữ liệu mẫu, đăng nhập, trang quản trị và bộ kiểm thử nền H2. |
| 10 | Quản lý nhóm hàng, thương hiệu, đơn vị tính và sản phẩm; kiểm tra dữ liệu nhập. |
| 11 | Quản lý thiết bị theo mã riêng, tình trạng, checklist kiểm tra và ảnh. |
| 12 | Chứng từ kho, ghi sổ nhập/xuất/chuyển, kiểm tra tồn và đảo chứng từ. |
| 13 | Danh mục công khai, tìm kiếm, ảnh, đăng/gỡ sản phẩm và thông tin khả dụng. |
| 14 | Tiếp nhận sửa chữa, báo giá, phân công, vật tư, ảnh và bàn giao. |
| 15 | Giỏ hàng, đơn web/quầy, giữ hàng, giao, thanh toán, trả và hoàn tiền. |
| 16 | Chính sách bảo hành, cấp bảo hành, tra cứu và yêu cầu bảo hành. |
| 17 | Dashboard và báo cáo bán hàng, tài chính, sửa chữa, tồn kho, bảo hành. |
| 18 | Hướng dẫn triển khai, sao lưu ảnh/DB, CI Java và trang giới thiệu tĩnh. |
| 19 | Kiểm thử liên thông, tách phiên giỏ, phân quyền, checklist và UAT. |
| 20 | Sửa tính tổng tiền, hoàn tiền, gửi lại yêu cầu và đối chiếu báo cáo. |
| 21 | Giới hạn đăng nhập, đổi mật khẩu, kiểm tra quyền/CSRF và audit. |
| 22 | Kiểm soát thao tác đồng thời, giao dịch ghi kho, thanh toán và sửa chữa. |
| 23 | Responsive, điều hướng, trang chủ, danh mục, giỏ, thanh toán và hỗ trợ. |
| 24 | Tối ưu tài nguyên, ảnh, catalog, SEO, riêng tư và tiếp cận. |

## Tài liệu gốc và kết quả đối chiếu

Các hướng dẫn chi tiết, UAT, kết quả kiểm thử và báo cáo cũ vẫn đọc được ở commit trước khi dọn. Các lệnh trong tài liệu gốc chỉ dùng để tra cứu, không dùng làm quy trình hiện tại.

- [README cũ, gồm các bước trước Tuần 9](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/README.md)
- [Báo cáo JSON Tuần 24](https://github.com/bichdaynekilo8n8/TIVAREK/tree/4c535fc0965cb55b716b491c5bf260fbc6ba9120/reports/week24)

### Tuần 9

- [KIEM_THU_TUAN9.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KIEM_THU_TUAN9.md)
- [THAY_DOI_TUAN9.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/THAY_DOI_TUAN9.md)
- [TUAN9_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN9_HOAN_CHINH.md)

### Tuần 10

- [KET_QUA_KIEM_THU_TUAN10.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN10.md)
- [TUAN10_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN10_HOAN_CHINH.md)

### Tuần 11

- [KET_QUA_KIEM_THU_TUAN11.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN11.md)
- [TUAN11_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN11_HOAN_CHINH.md)

### Tuần 12

- [HUONG_DAN_SUA_LOI_TUAN12.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/HUONG_DAN_SUA_LOI_TUAN12.md)
- [TUAN12_TUAN14_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN12_TUAN14_HOAN_CHINH.md)

### Tuần 13

- [TUAN13_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN13_HOAN_CHINH.md)

### Tuần 14

- [TUAN12_TUAN14_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN12_TUAN14_HOAN_CHINH.md)

### Tuần 15

- [HUONG_DAN_SUA_SQL_TUAN15.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/HUONG_DAN_SUA_SQL_TUAN15.md)
- [HUONG_DAN_TUAN15.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/HUONG_DAN_TUAN15.md)

### Tuần 16

- [HUONG_DAN_TUAN16.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/HUONG_DAN_TUAN16.md)

### Tuần 17

- [HUONG_DAN_TUAN17.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/HUONG_DAN_TUAN17.md)

### Tuần 18

- [KET_QUA_KIEM_THU_TUAN18.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN18.md)
- [TUAN18_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN18_HOAN_CHINH.md)

### Tuần 19

- [KET_QUA_KIEM_THU_TUAN19.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN19.md)
- [PHIEU_UAT_TUAN19.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/PHIEU_UAT_TUAN19.md)
- [TUAN19_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN19_HOAN_CHINH.md)

### Tuần 20

- [KET_QUA_KIEM_THU_TUAN20.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN20.md)
- [PHIEU_UAT_TUAN20.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/PHIEU_UAT_TUAN20.md)
- [TUAN20_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN20_HOAN_CHINH.md)

### Tuần 21

- [KET_QUA_KIEM_THU_TUAN21.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN21.md)
- [MA_TRAN_PHAN_QUYEN_TUAN21.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/MA_TRAN_PHAN_QUYEN_TUAN21.md)
- [PHIEU_UAT_TUAN21.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/PHIEU_UAT_TUAN21.md)
- [TUAN21_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN21_HOAN_CHINH.md)

### Tuần 22

- [KET_QUA_KIEM_THU_TUAN22.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN22.md)
- [PHIEU_UAT_TUAN22.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/PHIEU_UAT_TUAN22.md)
- [TUAN22_DATABASE_AUDIT.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN22_DATABASE_AUDIT.md)
- [TUAN22_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN22_HOAN_CHINH.md)

### Tuần 23

- [KET_QUA_KIEM_THU_TUAN23.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN23.md)
- [PHIEU_UAT_TUAN23.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/PHIEU_UAT_TUAN23.md)
- [TUAN23_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN23_HOAN_CHINH.md)

### Tuần 24

- [KET_QUA_HIEU_NANG_TUAN24.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_HIEU_NANG_TUAN24.md)
- [KET_QUA_KIEM_THU_TUAN24.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/KET_QUA_KIEM_THU_TUAN24.md)
- [PHIEU_UAT_TUAN24.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/PHIEU_UAT_TUAN24.md)
- [TUAN24_HOAN_CHINH.md](https://github.com/bichdaynekilo8n8/TIVAREK/blob/4c535fc0965cb55b716b491c5bf260fbc6ba9120/TUAN24_HOAN_CHINH.md)
