-- CHỈ DEVELOPMENT. Các tên/mã DEMO và số điện thoại TEST đều là dữ liệu giả.
-- Flyway DEV only. Only fictitious records, no enabled login.
-- Không ghi IDENTITY cứng: lấy ID qua mã nghiệp vụ.
INSERT INTO Users(LoginName,PasswordHash,DisplayName,IsActive)
VALUES ('demo.archived','$2b$12$cCWtwx8NrhNaUGeOcL670uLpnroHAKwJDDiry2zjhgRPGr47L3.l6','Nhân viên mẫu đã khóa',0);
SET @actor = (SELECT UserID FROM Users WHERE LoginName='demo.archived');


-- Chưa cấp quyền/role cho tài khoản demo đã khóa; không có tài khoản admin mặc định.

INSERT INTO Categories(CategoryCode,Name) VALUES
('LAPTOP','Laptop'),('TV','Tivi'),('ACCESSORY','Phụ kiện');
INSERT INTO Brands(BrandCode,Name) VALUES ('DELL','Dell'),('SAMSUNG','Samsung'),('GENERIC','Phổ thông');
INSERT INTO Units(UnitCode,Name) VALUES ('PIECE','Chiếc'),('SET','Bộ');
SET @laptop = (SELECT CategoryID FROM Categories WHERE CategoryCode='LAPTOP');
SET @tv = (SELECT CategoryID FROM Categories WHERE CategoryCode='TV');
SET @acc = (SELECT CategoryID FROM Categories WHERE CategoryCode='ACCESSORY');
SET @dell = (SELECT BrandID FROM Brands WHERE BrandCode='DELL');
SET @samsung = (SELECT BrandID FROM Brands WHERE BrandCode='SAMSUNG');
SET @generic = (SELECT BrandID FROM Brands WHERE BrandCode='GENERIC');
SET @piece = (SELECT UnitID FROM Units WHERE UnitCode='PIECE');

INSERT INTO Products(SKU,Name,CategoryID,BrandID,UnitID,StockMode,ListPrice) VALUES
('DEMO-DELL-5420','Laptop Dell Latitude 5420 i5 16GB 512GB',@laptop,@dell,@piece,'SERIALIZED',6500000),
('DEMO-TV-43','Tivi Samsung 43 inch',@tv,@samsung,@piece,'SERIALIZED',3500000),
('DEMO-MOUSE','Chuột USB',@acc,@generic,@piece,'BULK',90000),
('DEMO-HDMI','Cáp HDMI 1.5m',@acc,@generic,@piece,'BULK',70000);
SET @lapSku = (SELECT ProductID FROM Products WHERE SKU='DEMO-DELL-5420');
SET @tvSku = (SELECT ProductID FROM Products WHERE SKU='DEMO-TV-43');
SET @mouse = (SELECT ProductID FROM Products WHERE SKU='DEMO-MOUSE');
SET @hdmi = (SELECT ProductID FROM Products WHERE SKU='DEMO-HDMI');

INSERT INTO Customers(CustomerCode,FullName,Phone,Email) VALUES
('DEMO-KH001','Khách mẫu An','TEST-0001','an@example.invalid'),
('DEMO-KH002','Khách mẫu Bình','TEST-0002',NULL),
('DEMO-KH003','Khách mẫu Chi','TEST-0002',NULL);
-- Bình/Chi có cùng số liên hệ giả: số điện thoại KH không UNIQUE theo thiết kế.
SET @an = (SELECT CustomerID FROM Customers WHERE CustomerCode='DEMO-KH001');
SET @binh = (SELECT CustomerID FROM Customers WHERE CustomerCode='DEMO-KH002');
SET @chi = (SELECT CustomerID FROM Customers WHERE CustomerCode='DEMO-KH003');
INSERT INTO CustomerAddresses(CustomerID,RecipientName,RecipientPhone,AddressLine,WardText,ProvinceText,IsDefault)
VALUES (@an,'Khách mẫu An','TEST-0001','Địa chỉ mẫu 01','Xã mẫu','Quảng Ngãi',1);

INSERT INTO Devices(AssetTag,ProductID,OwnerCustomerID,ManufacturerSerial,DeviceDescription,ConditionGrade,AskingPrice)
VALUES ('DEMO-D001',@lapSku,NULL,'DEMO-SERIAL-A','Máy cửa hàng, có trầy nhẹ', 'GOOD',6200000),
('DEMO-D002',@lapSku,NULL,'DEMO-SERIAL-B','Máy cửa hàng, ngoại hình đẹp','LIKE_NEW',6800000),
('DEMO-D003',@tvSku,NULL,NULL,'Tivi cửa hàng đã kiểm tra','GOOD',3300000),
('DEMO-C001',NULL,@an,NULL,'Đầu đĩa khách gửi sửa, chưa có model trong Products','FAULTY',NULL);
SET @lap1 = (SELECT DeviceID FROM Devices WHERE AssetTag='DEMO-D001');
SET @lap2 = (SELECT DeviceID FROM Devices WHERE AssetTag='DEMO-D002');
SET @tv1 = (SELECT DeviceID FROM Devices WHERE AssetTag='DEMO-D003');
SET @customerDevice = (SELECT DeviceID FROM Devices WHERE AssetTag='DEMO-C001');

INSERT INTO StockLocations(LocationCode,Name,LocationType) VALUES
('DEMO-SALE','Kệ bán được','SALEABLE'),('DEMO-CHECK','Khu cách ly kiểm tra','QUARANTINE');
SET @loc = (SELECT LocationID FROM StockLocations WHERE LocationCode='DEMO-SALE');
-- Nhà cung cấp mẫu dành riêng cho DEVELOPMENT.
-- Số điện thoại TEST, không phải số liên hệ thực tế.

INSERT INTO Suppliers
(
    SupplierCode,
    Name,
    Phone,
    Address,
    TaxCode
)
VALUES
(
    'DEMO-SUP',
    'Nhà cung cấp mẫu',
    'TEST-0003',
    'Địa chỉ nhà cung cấp mẫu - Quảng Ngãi',
    NULL
);
SET @supplier = (SELECT SupplierID FROM Suppliers WHERE SupplierCode='DEMO-SUP');
INSERT INTO InventoryDocuments(DocumentCode,DocumentType,Status,CreatedBy,Reason)
VALUES ('DEMO-PN001','RECEIPT','DRAFT',@actor,'Nhập kho mẫu cho bài thực hành');
SET @receipt = (SELECT InventoryDocID FROM InventoryDocuments WHERE DocumentCode='DEMO-PN001');
INSERT INTO PurchaseReceipts(InventoryDocID,SupplierID,SupplierReference)
VALUES (@receipt,@supplier,'DEMO-REF-001');
INSERT INTO BulkStockEntries(InventoryDocID,ProductID,LocationID,Delta,UnitCost)
VALUES (@receipt,@mouse,@loc,20,50000),(@receipt,@hdmi,@loc,15,35000);
INSERT INTO DeviceStockEntries(InventoryDocID,DeviceID,FromLocationID,ToLocationID,UnitCost)
VALUES (@receipt,@lap1,NULL,@loc,5000000),(@receipt,@lap2,NULL,@loc,5500000),(@receipt,@tv1,NULL,@loc,2500000);
-- Chứng từ mẫu có dòng nhập hợp lệ trước khi POSTED; máy khách KHÔNG nhập vào kho.
UPDATE InventoryDocuments SET Status='POSTED' WHERE InventoryDocID=@receipt;

INSERT INTO SalesOrders(OrderCode,CustomerID,Channel,Status,CreatedBy) VALUES
('DEMO-DH001',@an,'COUNTER','DRAFT',@actor),
('DEMO-DH002',@an,'WEB','DRAFT',NULL),
('DEMO-DH003',@binh,'COUNTER','DRAFT',@actor);
SET @o1 = (SELECT OrderID FROM SalesOrders WHERE OrderCode='DEMO-DH001');
SET @o2 = (SELECT OrderID FROM SalesOrders WHERE OrderCode='DEMO-DH002');
SET @o3 = (SELECT OrderID FROM SalesOrders WHERE OrderCode='DEMO-DH003');
-- ==========================================================
-- SALES LINES - DỮ LIỆU ĐƠN HÀNG MẪU
-- ==========================================================

INSERT INTO SalesLines
(
    OrderID,
    `LineNo`,
    DescriptionSnapshot,
    UnitPrice,
    DiscountAmount,
    TaxRate,
    WarrantyDaysSnapshot
)
VALUES
(
    @o1, 1,
    'Laptop mẫu D001',
    6200000, 0, 0, 90
),
(
    @o1, 2,
    'Chuột USB',
    90000, 10000, 0, 30
),
(
    @o2, 1,
    'Cáp HDMI 1.5m',
    70000, 0, 0, 30
),
(
    @o3, 1,
    'Chuột USB',
    90000, 0, 0, 30
);

-- Lấy ID dòng bán laptop.
SET @laptopLine = (
    SELECT SaleLineID
    FROM SalesLines
    WHERE OrderID = @o1
      AND `LineNo` = 1
);

-- Lấy ID dòng bán chuột trong đơn DH001.
SET @mouseLine = (
    SELECT SaleLineID
    FROM SalesLines
    WHERE OrderID = @o1
      AND `LineNo` = 2
);

-- Lấy ID dòng bán HDMI.
SET @hdmiLine = (
    SELECT SaleLineID
    FROM SalesLines
    WHERE OrderID = @o2
      AND `LineNo` = 1
);

-- Lấy ID dòng bán chuột trong đơn DH003.
SET @mouseLine2 = (
    SELECT SaleLineID
    FROM SalesLines
    WHERE OrderID = @o3
      AND `LineNo` = 1
);

-- Liên kết dòng bán với thiết bị cụ thể.
INSERT INTO DeviceSaleLines
(
    SaleLineID,
    DeviceID
)
VALUES
(
    @laptopLine,
    @lap1
);

-- Liên kết dòng bán với sản phẩm BULK.
INSERT INTO BulkSaleLines
(
    SaleLineID,
    ProductID,
    Quantity
)
VALUES
(
    @mouseLine,
    @mouse,
    2
),
(
    @hdmiLine,
    @hdmi,
    3
),
(
    @mouseLine2,
    @mouse,
    1
);

-- Toàn bộ là đơn NHÁP:
-- Chưa thu tiền.
-- Chưa xuất kho.
-- Chưa tính doanh thu.
-- Toàn bộ là đơn NHÁP: chưa thu tiền, chưa xuất kho, chưa tính doanh thu.

INSERT INTO RepairTickets(TicketCode,DeviceID,CustomerID,ReceivedBy,ReportedProblem,IntakeCondition,TrackingTokenHash)
VALUES ('DEMO-SC001',@customerDevice,@an,@actor,'Không đọc được đĩa','Vỏ trầy, kèm dây nguồn',UNHEX(SHA2(UUID(),256)));
SET @ticket = (SELECT RepairTicketID FROM RepairTickets WHERE TicketCode='DEMO-SC001');
INSERT INTO RepairAccessories(RepairTicketID,ItemNo,Description,Quantity)
VALUES (@ticket,1,'Dây nguồn khách gửi',1);
INSERT INTO RepairEvents(RepairTicketID,FromStatus,ToStatus,Note,IsPublic,ActorID)
VALUES (@ticket,NULL,'RECEIVED','Đã tiếp nhận thiết bị mẫu',1,@actor);

INSERT INTO Categories(CategoryCode,Name) VALUES ('DESKTOP','Máy tính để bàn'),('DVD','Đầu đĩa');
INSERT INTO Brands(BrandCode,Name) VALUES ('HP','HP'),('ASUS','ASUS'),('SONY','Sony');
INSERT INTO Units(UnitCode,Name) VALUES ('CAI','Cái'),('SOI','Sợi');
INSERT INTO Devices(AssetTag,ProductID,ManufacturerSerial,DeviceDescription,ConditionGrade,AskingPrice,FaultDescription)
VALUES ('W11-DEMO-LAP-001',@lapSku,'W11-DEMO-SN-001','Máy minh họa Tuần 11, vỏ trầy nhẹ','GOOD',5200000,'Trầy nhẹ ở nắp máy'),
       ('W11-DEMO-LAP-002',@lapSku,'W11-DEMO-SN-002','Máy minh họa Tuần 11, cần kiểm tra pin','FAIR',4700000,'Pin sử dụng ngắn, cần kiểm tra');
INSERT INTO DeviceAttributeValues(DeviceID,AttributeID,ValueText)
SELECT d.DeviceID,a.AttributeID,
    CASE a.AttributeCode WHEN 'CPU' THEN 'Intel Core i5'
         WHEN 'RAM_GB' THEN IF(d.AssetTag='W11-DEMO-LAP-001','16','8')
         ELSE IF(d.AssetTag='W11-DEMO-LAP-001','256','512') END
FROM Devices d CROSS JOIN AttributeDefinitions a
WHERE d.AssetTag IN ('W11-DEMO-LAP-001','W11-DEMO-LAP-002') AND a.AttributeCode IN ('RAM_GB','SSD_GB','CPU');
UPDATE Products SET IsPublished=1 WHERE SKU IN ('DEMO-MOUSE','DEMO-HDMI');
UPDATE Devices SET IsPublished=1 WHERE AssetTag IN ('DEMO-D001','DEMO-D002','DEMO-D003');
