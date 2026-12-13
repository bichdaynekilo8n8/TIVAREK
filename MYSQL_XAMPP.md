# Chạy TIVAREK với MySQL / MariaDB trên Windows

**Không cần cài SQL Server.** Spring Boot chạy ứng dụng Java trên cổng 8080. Nút **MySQL** trong XAMPP thường chạy MariaDB trên cổng 3306. Apache chỉ cần nếu dùng phpMyAdmin. Không chép dự án Java vào `htdocs`.

## Lần đầu: khoảng 5 bước

1. Cài **JDK 21** (không chỉ JRE), đặt `JAVA_HOME` và mở lại PowerShell. Kiểm tra `java -version` và `javac -version` đều hiện 21. Maven Wrapper đi kèm dự án; cần mạng khi tải thư viện lần đầu.
2. Mở XAMPP Control Panel, bật **MySQL** và **Apache**. Vào [phpMyAdmin](http://localhost/phpmyadmin/), chạy `SELECT VERSION();`. Các migration dùng InnoDB, CTE, hàm cửa sổ, CHECK, cột sinh, view và trigger. Dùng phiên bản còn được hỗ trợ; nhánh SQL hướng đến MariaDB 10.4+ hoặc MySQL 8.0.16+.
3. Trong phpMyAdmin, chọn **SQL** rồi chạy [sql/mysql/00_create_database.sql](sql/mysql/00_create_database.sql) để tạo database **tivarek_dev** trống, UTF-8. Không nhập các file V1…V4 bằng tay; Flyway tự chạy theo thứ tự. Nếu database cùng tên đã có dữ liệu khác, **dừng và sao lưu**, không xóa hay bật baseline tự động.
4. Tạo user **tivarek_app** trong **Tài khoản người dùng / User accounts**. Chọn máy chủ cục bộ `127.0.0.1`, đặt mật khẩu riêng. Không cấp quyền toàn cục và không dùng tài khoản root cho website. Trong mục quyền theo database, chọn riêng **tivarek_dev**, cấp **SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, INDEX, REFERENCES, CREATE VIEW, SHOW VIEW, TRIGGER**. Nếu công cụ chọn host `localhost`, kiểm tra đúng cặp user/host mà MariaDB nhận khi kết nối TCP từ máy bạn. Không mở host `%`.
5. Tại thư mục chứa `pom.xml`, chạy **CHAY_TIVAREK.cmd** và nhập mật khẩu database. Khi log có `Started TivarekApplication`, mở [trang chủ](http://127.0.0.1:8080/), [đăng ký](http://127.0.0.1:8080/register), [đăng nhập](http://127.0.0.1:8080/login). Kiểm tra [health](http://127.0.0.1:8080/actuator/health) có `"status":"UP"`. Dừng bằng **Ctrl+C**.

**Muốn xem trang quản trị trong môi trường thực hành?** Dừng app và chạy một lần từ PowerShell trong thư mục dự án:

```powershell
.\scripts\start-mysql.ps1 -CreateDemoAccounts
```

Nhập **hai mật khẩu khác nhau** khi được hỏi: mật khẩu database và mật khẩu web mẫu (tối thiểu 12 ký tự, tối đa 72 byte UTF-8). Sáu tài khoản thực hành dùng chung mật khẩu web này khi được tạo: `w9.owner`, `w9.sales`, `w9.tech`, `w9.inventory`, `w9.customer`, `w9.other`. Script không đổi mật khẩu hay cấp thêm quyền cho tài khoản đã tồn tại. Các lần sau chạy **CHAY_TIVAREK.cmd** bình thường. Chỉ dùng các tài khoản này trên máy cá nhân, không đưa database mẫu ra Internet. `demo.archived` là bản ghi lịch sử bị khóa, không dùng để đăng nhập.

## Tùy chỉnh kết nối

Hồ sơ mặc định `mysql`: URL `jdbc:mariadb://127.0.0.1:3306/tivarek_dev`, user `tivarek_app`. Nếu XAMPP dùng cổng khác, ví dụ 3307, đặt biến **trong cùng cửa sổ PowerShell**:

```powershell
$env:TIVAREK_DB_URL = 'jdbc:mariadb://127.0.0.1:3307/tivarek_dev'
$env:TIVAREK_DB_USER = 'tivarek_app'
.\CHAY_TIVAREK.cmd
```

Dùng `jdbc:mysql://127.0.0.1:3306/tivarek_dev` **chỉ khi máy chủ là Oracle MySQL**. Có thể chạy `.\mvnw.cmd spring-boot:run` trực tiếp hoặc chạy `TivarekApplication` trong IDE nếu đã truyền `TIVAREK_DB_PASSWORD` bằng biến môi trường. Không để mật khẩu vào URL, Git, file cấu hình dùng chung hoặc tham số dòng lệnh.

## Kiểm tra và sửa lỗi

- **Connection refused:** kiểm tra MySQL trong XAMPP và cổng thực tế. Không chạy đồng thời hai server trên cùng cổng.
- **Access denied:** kiểm tra user, host, mật khẩu, quyền theo database; mật khẩu này không phải mật khẩu tài khoản website.
- **Unknown database:** tạo database ở bước 3. Nếu từng đặt biến SQL Server, kiểm tra biến `TIVAREK_DB_URL`, `SPRING_PROFILES_ACTIVE`, `SPRING_DATASOURCE_*` và cấu hình Run của IDE.
- **Flyway báo lỗi:** sao lưu trước. Kiểm tra quyền tạo view/trigger và lỗi SQL đầu tiên. DDL MySQL có thể tự commit từng lệnh; không xóa bảng lịch sử hoặc sửa checksum để bỏ qua lỗi. Khôi phục bản sao đã kiểm thử nếu migration bị gián đoạn. Không cấp quyền quản trị toàn máy chủ cho website để xử lý lỗi trigger.
- **PowerShell chặn script:** kiểm tra nguồn dự án và chính sách của máy. Có thể chạy qua IDE với biến môi trường như trên.
- Khi kiểm tra đúng database ở phpMyAdmin: `SELECT version, success FROM flyway_schema_history ORDER BY installed_rank;`. Bản dev có V1, V2, V3, V3.1 (dữ liệu mẫu), V4. Sau khi khởi động lại không lặp bản ghi.

## Test và triển khai

- `.\mvnw.cmd test` chạy bộ kiểm thử mặc định. Để chạy thêm kiểm thử MySQL thật, tạo database rỗng **riêng** như `tivarek_ci_test`, cấp quyền giống bước 4 cho user kiểm thử chuyên biệt. Cấp biến `TIVAREK_MYSQL_TEST_URL` (ví dụ `jdbc:mariadb://127.0.0.1:3306/tivarek_ci_test`), `TIVAREK_MYSQL_TEST_USER`, `TIVAREK_MYSQL_TEST_PASSWORD` rồi chạy `.\mvnw.cmd test "-Dtest=MySqlDialectTest,MySqlIntegrationTest"`. Test tích hợp chỉ nhận localhost/127.0.0.1, tên kết thúc `_test`. Flyway giữ schema và dữ liệu mẫu; thay đổi bên trong từng bài test được rollback.
- Production dùng **database trống riêng**, không tên `tivarek_dev` hoặc đuôi `_test`. Chọn **duy nhất** `SPRING_PROFILES_ACTIVE=mysql-prod`, cấp ba biến kết nối, đặt kết nối DB có TLS xác minh máy chủ nếu đi qua mạng. Dùng HTTPS sau reverse proxy tin cậy, cấu hình `TIVAREK_PUBLIC_BASE_URL` và `TIVAREK_UPLOAD_DIR` riêng. Không có tài khoản hay sản phẩm mẫu. Người quản trị CSDL phải xác nhận danh tính và gán vai trò nhân sự cần thiết cho đúng tài khoản đã đăng ký; khách tự đăng ký chỉ có vai trò khách hàng. Không dùng XAMPP/launcher dev để public. GitHub Pages chỉ chạy giao diện tĩnh.
- Sao lưu **cả database và ảnh** trước khi nâng cấp, kiểm tra khôi phục trên một máy thử. Nếu đã có SQL Server, giữ bản gốc và dùng hồ sơ lịch sử `dev`/`prod` riêng để đối chiếu khi chuyển. Đây là schema MySQL mới, **không tự sao chép dữ liệu SQL Server**. Chuyển bản sao dữ liệu nghiệp vụ vào database dàn dựng không có mẫu, theo thứ tự khóa ngoại; giữ ID, bcrypt, token nhị phân, UTC, số tiền và ảnh. Không nhập bảng `flyway_schema_history`, cột sinh hoặc rowversion cũ. Đối chiếu số hàng, vai trò, tồn kho, thanh toán, đơn và bảo hành trước khi chuyển môi trường thật.
