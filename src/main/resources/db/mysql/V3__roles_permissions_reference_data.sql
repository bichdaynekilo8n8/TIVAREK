INSERT INTO Roles(RoleCode,Name) VALUES
('OWNER','Chủ cửa hàng'),('SALES','Bán hàng'),('TECHNICIAN','Kỹ thuật'),
 ('INVENTORY','Quản lý kho'),('CUSTOMER','Khách hàng');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('ADMIN_ACCESS','Vào trang quản trị'),('CUSTOMER_READ','Xem danh sách khách hàng'),
 ('CUSTOMER_WRITE','Tạo và cập nhật khách hàng'),('CUSTOMER_SELF_READ','Xem hồ sơ cá nhân'),
 ('COST_READ','Xem giá nhập nội bộ'),('AUDIT_READ','Xem nhật ký thao tác');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('ADMIN_ACCESS','CUSTOMER_READ','CUSTOMER_WRITE','COST_READ','AUDIT_READ');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('ADMIN_ACCESS','CUSTOMER_READ','CUSTOMER_WRITE');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='TECHNICIAN' AND p.PermissionCode IN ('ADMIN_ACCESS');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='INVENTORY' AND p.PermissionCode IN ('ADMIN_ACCESS','COST_READ');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='CUSTOMER' AND p.PermissionCode IN ('CUSTOMER_SELF_READ');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('PRODUCT_READ','Xem sản phẩm nội bộ'),('PRODUCT_WRITE','Thêm, sửa, ngừng kinh doanh sản phẩm'),
 ('CATALOG_WRITE','Quản lý danh mục, thương hiệu, đơn vị tính');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('PRODUCT_READ','PRODUCT_WRITE','CATALOG_WRITE');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('PRODUCT_READ');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='INVENTORY' AND p.PermissionCode IN ('PRODUCT_READ','PRODUCT_WRITE','CATALOG_WRITE');

INSERT INTO AttributeDefinitions(AttributeCode,Name,UnitLabel,ValueType) VALUES
('CPU','Bộ xử lý',NULL,'TEXT'),('RAM_GB','RAM','GB','INTEGER'),
 ('SSD_GB','SSD','GB','INTEGER'),('HDD_GB','HDD','GB','INTEGER'),
 ('SCREEN_INCH','Kích thước màn hình','inch','DECIMAL'),
 ('RESOLUTION','Độ phân giải',NULL,'TEXT'),('OS','Hệ điều hành',NULL,'TEXT');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('DEVICE_READ','Xem thiết bị của cửa hàng'),('DEVICE_WRITE','Thêm sửa hồ sơ và giá thiết bị'),
 ('DEVICE_IMAGE_WRITE','Quản lý ảnh thiết bị'),('DEVICE_CHECK_WRITE','Ghi kết quả kiểm tra thiết bị');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('DEVICE_READ','DEVICE_WRITE','DEVICE_IMAGE_WRITE','DEVICE_CHECK_WRITE');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='INVENTORY' AND p.PermissionCode IN ('DEVICE_READ','DEVICE_WRITE','DEVICE_IMAGE_WRITE','DEVICE_CHECK_WRITE');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('DEVICE_READ');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='TECHNICIAN' AND p.PermissionCode IN ('DEVICE_READ','DEVICE_IMAGE_WRITE','DEVICE_CHECK_WRITE');

INSERT INTO Permissions(PermissionCode, Name) VALUES
('STOCK_READ', 'Xem tồn kho'),
          ('STOCK_RECEIVE', 'Nhập kho'),
          ('STOCK_ISSUE', 'Xuất kho'),
          ('STOCK_TRANSFER', 'Chuyển kho'),
          ('STOCK_ADJUST', 'Điều chỉnh tồn kho');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('REPAIR_READ','Xem danh sách phiếu sửa'),
 ('REPAIR_INTAKE','Tiếp nhận máy sửa'),
 ('REPAIR_ASSIGN','Phân công kỹ thuật viên'),
 ('REPAIR_WORK','Chẩn đoán và ghi nhật ký sửa chữa'),
 ('REPAIR_QUOTE','Lập và gửi báo giá'),
 ('REPAIR_HANDOVER','Bàn giao máy sửa');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('REPAIR_READ','REPAIR_INTAKE','REPAIR_ASSIGN','REPAIR_WORK','REPAIR_QUOTE','REPAIR_HANDOVER');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('REPAIR_READ','REPAIR_INTAKE','REPAIR_QUOTE','REPAIR_HANDOVER');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='TECHNICIAN' AND p.PermissionCode IN ('REPAIR_READ','REPAIR_WORK','REPAIR_QUOTE');

INSERT INTO StockLocations(LocationCode,Name,LocationType) VALUES
('BAN_HANG','Kho bán hàng','SALEABLE'),
 ('CACH_LY','Khu kiểm tra và cách ly','QUARANTINE'),
 ('HANG_LOI','Hàng lỗi','DAMAGED');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('SALE_READ','Xem đơn bán hàng'),
 ('SALE_CREATE','Lập đơn bán tại quầy'),
 ('SALE_CONFIRM','Xác nhận và giữ tồn bán'),
 ('SALE_FULFILL','Giao hàng theo sổ kho'),
 ('SALE_PAYMENT','Ghi nhận thanh toán'),
 ('SALE_RETURN','Nhận trả hàng'),
 ('SALE_REFUND','Hoàn tiền bán hàng'),
 ('SALE_SELF_READ','Xem đơn bán thuộc tài khoản');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('SALE_READ','SALE_CREATE','SALE_CONFIRM','SALE_FULFILL','SALE_PAYMENT','SALE_RETURN','SALE_REFUND','SALE_SELF_READ');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('SALE_READ','SALE_CREATE','SALE_CONFIRM','SALE_PAYMENT');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='INVENTORY' AND p.PermissionCode IN ('SALE_READ','SALE_FULFILL','SALE_RETURN');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='CUSTOMER' AND p.PermissionCode IN ('SALE_SELF_READ');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('WARRANTY_READ','Xem phiếu và yêu cầu bảo hành'),
 ('WARRANTY_POLICY_MANAGE','Quản lý chính sách bảo hành'),
 ('WARRANTY_TOKEN_ISSUE','Cấp lại mã tra cứu bí mật cho khách'),
 ('WARRANTY_CLAIM_PROCESS','Tiếp nhận và xử lý yêu cầu bảo hành'),
 ('WARRANTY_CLAIM_APPROVE','Phê duyệt hoặc từ chối yêu cầu bảo hành'),
 ('WARRANTY_SELF_READ','Xem bảo hành của tài khoản khách');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('WARRANTY_READ','WARRANTY_POLICY_MANAGE','WARRANTY_TOKEN_ISSUE','WARRANTY_CLAIM_PROCESS','WARRANTY_CLAIM_APPROVE','WARRANTY_SELF_READ');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('WARRANTY_READ','WARRANTY_CLAIM_PROCESS','WARRANTY_TOKEN_ISSUE');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='TECHNICIAN' AND p.PermissionCode IN ('WARRANTY_READ','WARRANTY_CLAIM_PROCESS');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='CUSTOMER' AND p.PermissionCode IN ('WARRANTY_SELF_READ');

INSERT INTO Permissions(PermissionCode,Name) VALUES
('REPORT_OVERVIEW','Xem dashboard tổng hợp và các chỉ số tài chính'),
 ('REPORT_SALES','Xem thống kê bán hàng'),
 ('REPORT_FINANCE','Xem dòng tiền và chi phí cửa hàng'),
 ('REPORT_REPAIRS','Xem thống kê hoạt động sửa chữa'),
 ('REPORT_STOCK','Xem báo cáo số lượng tồn kho'),
 ('REPORT_WARRANTIES','Xem báo cáo bảo hành');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='OWNER' AND p.PermissionCode IN ('REPORT_OVERVIEW','REPORT_SALES','REPORT_FINANCE','REPORT_REPAIRS','REPORT_STOCK','REPORT_WARRANTIES');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='SALES' AND p.PermissionCode IN ('REPORT_SALES','REPORT_WARRANTIES');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='INVENTORY' AND p.PermissionCode IN ('REPORT_STOCK');

INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID FROM Roles r CROSS JOIN Permissions p
WHERE r.RoleCode='TECHNICIAN' AND p.PermissionCode IN ('REPORT_REPAIRS','REPORT_WARRANTIES');
