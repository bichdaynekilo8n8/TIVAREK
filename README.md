# TIVAREK · MySQL / MariaDB (XAMPP)

**Bắt đầu từ [hướng dẫn MySQL / XAMPP](MYSQL_XAMPP.md).** Không cần SQL Server.

1. Cài JDK 21, bật MySQL trong XAMPP. Tạo database bằng [00_create_database.sql](sql/mysql/00_create_database.sql) và cấp quyền riêng cho `tivarek_app` theo hướng dẫn.
2. Chạy **CHAY_TIVAREK.cmd** và nhập mật khẩu DB. Flyway khởi tạo schema và dữ liệu thực hành.
3. Mở [cửa hàng](http://127.0.0.1:8080/) · [đăng ký](http://127.0.0.1:8080/register) · [đăng nhập](http://127.0.0.1:8080/login).

Mặc định không bật tài khoản quản trị mẫu. Xem hướng dẫn để tạo tài khoản thực hành hoặc chạy profile **mysql-prod** riêng. **Dữ liệu SQL Server cũ không tự chuyển**; cần sao lưu và đối chiếu trước khi chuyển. GitHub Pages chỉ phục vụ trang tĩnh.

## Kiểm thử

Trên Windows, chạy `.\KIEM_THU.cmd` để build và chạy JUnit/H2; không cần máy chủ SQL.
- `.\KIEM_THU.cmd mysql`: kiểm thử MariaDB/MySQL trên database cục bộ riêng kết thúc bằng `_test`; xem cách cấu hình trong [hướng dẫn MySQL/XAMPP](MYSQL_XAMPP.md).
- `.\KIEM_THU.cmd web`: kiểm tra HTTP chỉ đọc trên ứng dụng đang chạy tại `127.0.0.1:8080`.

## Lịch sử

[Xem nhật ký Tuần 6–24](NHAT_KY_TUAN.md). Tài liệu SQL Server và launcher các tuần cũ chỉ dùng để đối chiếu bản cũ.
