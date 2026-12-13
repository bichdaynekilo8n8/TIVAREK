-- TIVAREK: schema MySQL 8.0.16+ / MariaDB 10.4+. UTC DATETIME; JDBC sets session time_zone.
-- Fresh database only. Historical SQL Server Flyway checksums are not reused here.
-- Nullable unique keys allow multiple NULLs; generated keys enforce filtered uniqueness.
-- Tài khoản nhân viên hoặc khách đăng nhập; không bắt buộc khách vãng lai có tài khoản.

CREATE TABLE `Users` (
    `UserID` bigint AUTO_INCREMENT NOT NULL,
    `LoginName` varchar(100) NOT NULL,
    `PasswordHash` varchar(255) CHARACTER SET ascii COLLATE ascii_bin NOT NULL,
    `DisplayName` varchar(180) NOT NULL,
    `IsActive` BIT(1) NOT NULL DEFAULT 1,
    `CreatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `Version` binary(8) NOT NULL DEFAULT X'0000000000000001',
    PRIMARY KEY (`UserID`),
    CONSTRAINT `UQ_Users_1` UNIQUE (`LoginName`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Vai trò OWNER, SALES, TECHNICIAN, INVENTORY, CUSTOMER.

CREATE TABLE `Roles` (
    `RoleID` bigint AUTO_INCREMENT NOT NULL,
    `RoleCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    PRIMARY KEY (`RoleID`),
    CONSTRAINT `UQ_Roles_1` UNIQUE (`RoleCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Quyền theo hành động, ví dụ REPAIR_QUOTE_APPROVE.

CREATE TABLE `Permissions` (
    `PermissionID` bigint AUTO_INCREMENT NOT NULL,
    `PermissionCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    PRIMARY KEY (`PermissionID`),
    CONSTRAINT `UQ_Permissions_1` UNIQUE (`PermissionCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Quan hệ nhiều–nhiều tài khoản–vai trò.

CREATE TABLE `UserRoles` (
    `UserID` bigint NOT NULL,
    `RoleID` bigint NOT NULL,
    PRIMARY KEY (`UserID`, `RoleID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Quan hệ nhiều–nhiều vai trò–quyền.

CREATE TABLE `RolePermissions` (
    `RoleID` bigint NOT NULL,
    `PermissionID` bigint NOT NULL,
    PRIMARY KEY (`RoleID`, `PermissionID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Hồ sơ khách mua hoặc gửi sửa. Số điện thoại có thể dùng chung, không ép UNIQUE.

CREATE TABLE `Customers` (
    `CustomerID` bigint AUTO_INCREMENT NOT NULL,
    `CustomerCode` varchar(40) NOT NULL,
    `FullName` varchar(180) NOT NULL,
    `Phone` varchar(25) NOT NULL,
    `Email` varchar(254) NULL,
    `UserID` bigint NULL,
    `CreatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (`CustomerID`),
    CONSTRAINT `UQ_Customers_1` UNIQUE (`CustomerCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Địa chỉ có cấu trúc lưu theo khách; không áp đặt mã địa giới cũ.

CREATE TABLE `CustomerAddresses` (
    `AddressID` bigint AUTO_INCREMENT NOT NULL,
    `CustomerID` bigint NOT NULL,
    `RecipientName` varchar(180) NOT NULL,
    `RecipientPhone` varchar(25) NOT NULL,
    `AddressLine` varchar(250) NOT NULL,
    `WardText` varchar(120) NOT NULL,
    `ProvinceText` varchar(120) NOT NULL,
    `IsDefault` BIT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (`AddressID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Danh mục phân cấp: tivi, laptop, phụ kiện, linh kiện…

CREATE TABLE `Categories` (
    `CategoryID` bigint AUTO_INCREMENT NOT NULL,
    `CategoryCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `ParentCategoryID` bigint NULL,
    `IsActive` BIT(1) NOT NULL DEFAULT 1,
    Revision int NOT NULL DEFAULT 0,
    CodeKey varchar(40) GENERATED ALWAYS AS (UPPER(TRIM(CategoryCode))) STORED,
    CONSTRAINT UX_Categories_CodeKey UNIQUE (CodeKey),
    PRIMARY KEY (`CategoryID`),
    CONSTRAINT `UQ_Categories_1` UNIQUE (`CategoryCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thương hiệu sản phẩm.

CREATE TABLE `Brands` (
    `BrandID` bigint AUTO_INCREMENT NOT NULL,
    `BrandCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    IsActive BIT(1) NOT NULL DEFAULT 1,
    Revision int NOT NULL DEFAULT 0,
    CodeKey varchar(40) GENERATED ALWAYS AS (UPPER(TRIM(BrandCode))) STORED,
    CONSTRAINT UX_Brands_CodeKey UNIQUE (CodeKey),
    PRIMARY KEY (`BrandID`),
    CONSTRAINT `UQ_Brands_1` UNIQUE (`BrandCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Đơn vị nguyên: chiếc, cái, bộ. Mỗi SKU dùng một đơn vị; không hỗ trợ quy đổi đóng gói ở bản này.

CREATE TABLE `Units` (
    `UnitID` bigint AUTO_INCREMENT NOT NULL,
    `UnitCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    IsActive BIT(1) NOT NULL DEFAULT 1,
    Revision int NOT NULL DEFAULT 0,
    CodeKey varchar(40) GENERATED ALWAYS AS (UPPER(TRIM(UnitCode))) STORED,
    CONSTRAINT UX_Units_CodeKey UNIQUE (CodeKey),
    PRIMARY KEY (`UnitID`),
    CONSTRAINT `UQ_Units_1` UNIQUE (`UnitCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Một SKU/model/cấu hình chuẩn. Khác RAM/SSD/cấu hình bán thì tạo SKU khác; không có số tồn hoặc serial tại đây.

CREATE TABLE `Products` (
    `ProductID` bigint AUTO_INCREMENT NOT NULL,
    `SKU` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `CategoryID` bigint NOT NULL,
    `BrandID` bigint NULL,
    `UnitID` bigint NOT NULL,
    `StockMode` varchar(24) NOT NULL,
    `ListPrice` decimal(19,2) NOT NULL,
    `IsActive` BIT(1) NOT NULL DEFAULT 1,
    Description varchar(2000) NULL,
    Revision int NOT NULL DEFAULT 0,
    CreatedAt datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    UpdatedAt datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    IsPublished BIT(1) NOT NULL DEFAULT 0,
    SKUKey varchar(40) GENERATED ALWAYS AS (UPPER(TRIM(SKU))) STORED,
    CONSTRAINT CK_Products_NameNotBlank CHECK (CHAR_LENGTH(TRIM(Name))>0),
    CONSTRAINT CK_Products_SKUNotBlank CHECK (CHAR_LENGTH(TRIM(SKU))>0),
    CONSTRAINT UX_Products_SKUKey UNIQUE (SKUKey),
    PRIMARY KEY (`ProductID`),
    CONSTRAINT `UQ_Products_1` UNIQUE (`SKU`),
    CONSTRAINT `CK_Products_1` CHECK (`StockMode` IN ('SERIALIZED', 'BULK')),
    CONSTRAINT `CK_Products_2` CHECK (`ListPrice` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mỗi hàng một ảnh; thứ tự duy nhất trong sản phẩm.

CREATE TABLE `ProductImages` (
    `ImageID` bigint AUTO_INCREMENT NOT NULL,
    `ProductID` bigint NOT NULL,
    `ImageURL` varchar(600) NOT NULL,
    `SortOrder` int NOT NULL,
    PRIMARY KEY (`ImageID`),
    CONSTRAINT `UQ_ProductImages_1` UNIQUE (`ProductID`, `SortOrder`),
    CONSTRAINT `CK_ProductImages_1` CHECK (`SortOrder` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Định nghĩa một thông số; đơn vị là quy ước của thông số.

CREATE TABLE `AttributeDefinitions` (
    `AttributeID` bigint AUTO_INCREMENT NOT NULL,
    `AttributeCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `UnitLabel` varchar(30) NULL,
    `ValueType` varchar(24) NOT NULL,
    PRIMARY KEY (`AttributeID`),
    CONSTRAINT `UQ_AttributeDefinitions_1` UNIQUE (`AttributeCode`),
    CONSTRAINT `CK_AttributeDefinitions_1` CHECK (`ValueType` IN ('TEXT', 'INTEGER', 'DECIMAL', 'BOOLEAN'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Một giá trị nguyên tử cho mỗi cặp SKU–thông số. ValueText phải parse được theo ValueType ở service.

CREATE TABLE `ProductAttributeValues` (
    `ProductID` bigint NOT NULL,
    `AttributeID` bigint NOT NULL,
    `ValueText` varchar(250) NOT NULL,
    PRIMARY KEY (`ProductID`, `AttributeID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Một máy vật lý. Gồm hàng của cửa hàng và máy khách gửi; ProductID được NULL để tiếp nhận model lạ.

CREATE TABLE `Devices` (
    `DeviceID` bigint AUTO_INCREMENT NOT NULL,
    `AssetTag` varchar(40) NOT NULL,
    `ProductID` bigint NULL,
    `OwnerCustomerID` bigint NULL,
    `ManufacturerSerial` varchar(100) NULL,
    `DeviceDescription` varchar(2000) NOT NULL,
    `ConditionGrade` varchar(24) NOT NULL,
    `AskingPrice` decimal(19,2) NULL,
    `Version` binary(8) NOT NULL DEFAULT X'0000000000000001',
    FaultDescription varchar(2000) NULL,
    CreatedAt datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    UpdatedAt datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    IsPublished BIT(1) NOT NULL DEFAULT 0,
    AssetTagKey varchar(40) GENERATED ALWAYS AS (UPPER(TRIM(AssetTag))) STORED,
    CONSTRAINT CK_Devices_AssetTagNotBlank CHECK (CHAR_LENGTH(TRIM(AssetTag))>0),
    CONSTRAINT UX_Devices_AssetTagKey UNIQUE (AssetTagKey),
    PRIMARY KEY (`DeviceID`),
    CONSTRAINT `UQ_Devices_1` UNIQUE (`AssetTag`),
    CONSTRAINT `CK_Devices_1` CHECK (`ConditionGrade` IN ('NEW', 'LIKE_NEW', 'GOOD', 'FAIR', 'FAULTY')),
    CONSTRAINT `CK_Devices_2` CHECK (`AskingPrice` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Ảnh thật từng máy, gồm ảnh lỗi/tình trạng.

CREATE TABLE `DeviceImages` (
    `ImageID` bigint AUTO_INCREMENT NOT NULL,
    `DeviceID` bigint NOT NULL,
    `ImageURL` varchar(600) NOT NULL,
    `SortOrder` int NOT NULL,
    PRIMARY KEY (`ImageID`),
    CONSTRAINT `UQ_DeviceImages_1` UNIQUE (`DeviceID`, `SortOrder`),
    CONSTRAINT `CK_DeviceImages_1` CHECK (`SortOrder` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lần kiểm định tình trạng một máy trước nhập/bán/sau sửa.

CREATE TABLE `DeviceChecks` (
    `CheckID` bigint AUTO_INCREMENT NOT NULL,
    `DeviceID` bigint NOT NULL,
    `CheckedBy` bigint NOT NULL,
    `CheckedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `Findings` varchar(2000) NOT NULL,
    `Result` varchar(24) NOT NULL,
    PRIMARY KEY (`CheckID`),
    CONSTRAINT `CK_DeviceChecks_1` CHECK (`Result` IN ('PASS', 'FAIL', 'NEEDS_REPAIR'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nhà cung cấp, gồm cá nhân bán lại máy cũ.

CREATE TABLE `Suppliers` (
    `SupplierID` bigint AUTO_INCREMENT NOT NULL,
    `SupplierCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `Phone` varchar(25) NOT NULL,
    `Address` varchar(2000) NULL,
    `TaxCode` varchar(30) NULL,
    PRIMARY KEY (`SupplierID`),
    CONSTRAINT `UQ_Suppliers_1` UNIQUE (`SupplierCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Vị trí vật lý của tài sản cửa hàng: kho bán, khu cách ly, hàng lỗi. Máy khách không ghi vào sổ kho tài sản.

CREATE TABLE `StockLocations` (
    `LocationID` bigint AUTO_INCREMENT NOT NULL,
    `LocationCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `LocationType` varchar(24) NOT NULL,
    `IsActive` BIT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (`LocationID`),
    CONSTRAINT `UQ_StockLocations_1` UNIQUE (`LocationCode`),
    CONSTRAINT `CK_StockLocations_1` CHECK (`LocationType` IN ('SALEABLE', 'QUARANTINE', 'DAMAGED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chứng từ kho chung; chỉ POSTED mới có tác dụng tồn. Đảo bằng chứng từ bù, không sửa sổ đã ghi.

CREATE TABLE `InventoryDocuments` (
    `InventoryDocID` bigint AUTO_INCREMENT NOT NULL,
    `DocumentCode` varchar(40) NOT NULL,
    `DocumentType` varchar(24) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'DRAFT',
    `OccurredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `CreatedBy` bigint NOT NULL,
    `Reason` varchar(2000) NOT NULL,
    PRIMARY KEY (`InventoryDocID`),
    CONSTRAINT `UQ_InventoryDocuments_1` UNIQUE (`DocumentCode`),
    CONSTRAINT `CK_InventoryDocuments_1` CHECK (`DocumentType` IN ('RECEIPT', 'SALE_ISSUE', 'SALE_RETURN', 'REPAIR_USE', 'TRANSFER', 'ADJUSTMENT', 'REVERSAL')),
    CONSTRAINT `CK_InventoryDocuments_2` CHECK (`Status` IN ('DRAFT', 'POSTED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Phần mở rộng của chứng từ RECEIPT; giá nhập nằm trong từng bút toán.

CREATE TABLE `PurchaseReceipts` (
    `InventoryDocID` bigint NOT NULL,
    `SupplierID` bigint NOT NULL,
    `SupplierReference` varchar(100) NULL,
    PRIMARY KEY (`InventoryDocID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Sổ kho số lượng có dấu. Một hàng = một SKU tại một vị trí, thuộc một chứng từ.

CREATE TABLE `BulkStockEntries` (
    `BulkEntryID` bigint AUTO_INCREMENT NOT NULL,
    `InventoryDocID` bigint NOT NULL,
    `ProductID` bigint NOT NULL,
    `LocationID` bigint NOT NULL,
    `Delta` int NOT NULL,
    `UnitCost` decimal(19,2) NOT NULL,
    PRIMARY KEY (`BulkEntryID`),
    CONSTRAINT `CK_BulkStockEntries_1` CHECK (`Delta` <> 0),
    CONSTRAINT `CK_BulkStockEntries_2` CHECK (`UnitCost` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Một lần di chuyển đúng một máy cửa hàng; From NULL: nhập ngoài; To NULL: xuất ngoài.

CREATE TABLE `DeviceStockEntries` (
    `DeviceEntryID` bigint AUTO_INCREMENT NOT NULL,
    `InventoryDocID` bigint NOT NULL,
    `DeviceID` bigint NOT NULL,
    `FromLocationID` bigint NULL,
    `ToLocationID` bigint NULL,
    `UnitCost` decimal(19,2) NOT NULL,
    PRIMARY KEY (`DeviceEntryID`),
    CONSTRAINT `UQ_DeviceStockEntries_1` UNIQUE (`InventoryDocID`, `DeviceID`),
    CONSTRAINT `CK_DeviceStockEntries_1` CHECK ((`FromLocationID` IS NOT NULL OR `ToLocationID` IS NOT NULL) AND (`FromLocationID` IS NULL OR `ToLocationID` IS NULL OR `FromLocationID` <> `ToLocationID`)),
    CONSTRAINT `CK_DeviceStockEntries_2` CHECK (`UnitCost` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Liên kết chứng từ gốc và chứng từ đảo; một gốc chỉ được đảo một lần.

CREATE TABLE `InventoryReversals` (
    `OriginalDocID` bigint NOT NULL,
    `ReversalDocID` bigint NOT NULL,
    PRIMARY KEY (`OriginalDocID`),
    CONSTRAINT `UQ_InventoryReversals_1` UNIQUE (`ReversalDocID`),
    CONSTRAINT `CK_InventoryReversals_1` CHECK (`OriginalDocID` <> `ReversalDocID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Đơn khách đăng nhập hoặc khách vãng lai. Không lưu tổng tiền/tổng đã thu.

CREATE TABLE `SalesOrders` (
    `OrderID` bigint AUTO_INCREMENT NOT NULL,
    `OrderCode` varchar(40) NOT NULL,
    `CustomerID` bigint NULL,
    `Channel` varchar(24) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'DRAFT',
    `OrderedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `CreatedBy` bigint NULL,
    `Version` binary(8) NOT NULL DEFAULT X'0000000000000001',
    CompletedAt datetime(3) NULL,
    PRIMARY KEY (`OrderID`),
    CONSTRAINT `UQ_SalesOrders_1` UNIQUE (`OrderCode`),
    CONSTRAINT `CK_SalesOrders_1` CHECK (`Channel` IN ('WEB', 'COUNTER')),
    CONSTRAINT `CK_SalesOrders_2` CHECK (`Status` IN ('DRAFT', 'CONFIRMED', 'FULFILLING', 'COMPLETED', 'CANCELLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thông tin người nhận và địa chỉ đã chốt riêng cho đơn, không phụ thuộc thay đổi hồ sơ khách.

CREATE TABLE `OrderShipping` (
    `OrderID` bigint NOT NULL,
    `RecipientName` varchar(180) NOT NULL,
    `RecipientPhone` varchar(25) NOT NULL,
    `AddressSnapshot` varchar(2000) NULL,
    `ShippingFee` decimal(19,2) NOT NULL,
    `FulfillmentMethod` varchar(24) NOT NULL,
    PRIMARY KEY (`OrderID`),
    CONSTRAINT `CK_OrderShipping_1` CHECK (`FulfillmentMethod` = 'PICKUP' OR `AddressSnapshot` IS NOT NULL),
    CONSTRAINT `CK_OrderShipping_2` CHECK (`ShippingFee` >= 0),
    CONSTRAINT `CK_OrderShipping_3` CHECK (`FulfillmentMethod` IN ('PICKUP', 'DELIVERY'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Phần chung của dòng bán. Phải có đúng một loại con BulkSaleLines hoặc DeviceSaleLines.

CREATE TABLE `SalesLines` (
    `SaleLineID` bigint AUTO_INCREMENT NOT NULL,
    `OrderID` bigint NOT NULL,
    `LineNo` int NOT NULL,
    `DescriptionSnapshot` varchar(250) NOT NULL,
    `UnitPrice` decimal(19,2) NOT NULL,
    `DiscountAmount` decimal(19,2) NOT NULL DEFAULT 0,
    `TaxRate` decimal(5,2) NOT NULL DEFAULT 0,
    `WarrantyDaysSnapshot` int NOT NULL,
    PRIMARY KEY (`SaleLineID`),
    CONSTRAINT `UQ_SalesLines_1` UNIQUE (`OrderID`, `LineNo`),
    CONSTRAINT `CK_SalesLines_1` CHECK (`LineNo` > 0),
    CONSTRAINT `CK_SalesLines_2` CHECK (`TaxRate` BETWEEN 0 AND 100),
    CONSTRAINT `CK_SalesLines_3` CHECK (`WarrantyDaysSnapshot` >= 0),
    CONSTRAINT `CK_SalesLines_4` CHECK (`UnitPrice` >= 0),
    CONSTRAINT `CK_SalesLines_5` CHECK (`DiscountAmount` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dòng bán SKU theo số lượng, chỉ StockMode BULK.

CREATE TABLE `BulkSaleLines` (
    `SaleLineID` bigint NOT NULL,
    `ProductID` bigint NOT NULL,
    `Quantity` int NOT NULL,
    PRIMARY KEY (`SaleLineID`),
    CONSTRAINT `CK_BulkSaleLines_1` CHECK (`Quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dòng bán đúng một máy. Không chép ProductID vì DeviceID đã xác định ProductID.

CREATE TABLE `DeviceSaleLines` (
    `SaleLineID` bigint NOT NULL,
    `DeviceID` bigint NOT NULL,
    PRIMARY KEY (`SaleLineID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Giữ số lượng cho dòng bán tại một vị trí; SKU suy từ BulkSaleLines.

CREATE TABLE `BulkReservations` (
    `ReservationID` bigint AUTO_INCREMENT NOT NULL,
    `SaleLineID` bigint NOT NULL,
    `LocationID` bigint NOT NULL,
    `Quantity` int NOT NULL,
    `CreatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `ExpiresAt` datetime(3) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'ACTIVE',
    PRIMARY KEY (`ReservationID`),
    CONSTRAINT `CK_BulkReservations_1` CHECK (`ExpiresAt` > `CreatedAt`),
    CONSTRAINT `CK_BulkReservations_2` CHECK (`Quantity` > 0),
    CONSTRAINT `CK_BulkReservations_3` CHECK (`Status` IN ('ACTIVE', 'RELEASED', 'CONSUMED', 'EXPIRED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lịch sử các lần giữ một dòng máy; máy suy từ DeviceSaleLines.

CREATE TABLE `DeviceReservations` (
    `ReservationID` bigint AUTO_INCREMENT NOT NULL,
    `SaleLineID` bigint NOT NULL,
    `CreatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `ExpiresAt` datetime(3) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'ACTIVE',
    PRIMARY KEY (`ReservationID`),
    CONSTRAINT `CK_DeviceReservations_1` CHECK (`ExpiresAt` > `CreatedAt`),
    CONSTRAINT `CK_DeviceReservations_2` CHECK (`Status` IN ('ACTIVE', 'RELEASED', 'CONSUMED', 'EXPIRED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Khóa giữ độc quyền: DeviceID PK chặn hai người giữ cùng máy. ReservationID cũng là khóa ứng viên.

CREATE TABLE `ActiveDeviceReservations` (
    `DeviceID` bigint NOT NULL,
    `ReservationID` bigint NOT NULL,
    PRIMARY KEY (`DeviceID`),
    CONSTRAINT `UQ_ActiveDeviceReservations_1` UNIQUE (`ReservationID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lần bàn giao/xuất cho đơn; hỗ trợ giao từng phần.

CREATE TABLE `SalesDeliveries` (
    `InventoryDocID` bigint NOT NULL,
    `OrderID` bigint NOT NULL,
    `Carrier` varchar(100) NULL,
    `TrackingCode` varchar(100) NULL,
    PRIMARY KEY (`InventoryDocID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chỉ rõ bút toán xuất số lượng phục vụ dòng bán nào; số lượng lấy -Delta.

CREATE TABLE `SaleBulkIssues` (
    `BulkEntryID` bigint NOT NULL,
    `SaleLineID` bigint NOT NULL,
    PRIMARY KEY (`BulkEntryID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chỉ rõ lần xuất máy phục vụ dòng bán nào; không lặp DeviceID.

CREATE TABLE `SaleDeviceIssues` (
    `DeviceEntryID` bigint NOT NULL,
    `SaleLineID` bigint NOT NULL,
    PRIMARY KEY (`DeviceEntryID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Phiếu nhận trả thuộc đơn gốc; tiền hoàn theo Payments OUT.

CREATE TABLE `SalesReturns` (
    `InventoryDocID` bigint NOT NULL,
    `OrderID` bigint NOT NULL,
    `ReturnReason` varchar(2000) NOT NULL,
    PRIMARY KEY (`InventoryDocID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bút toán nhập trả của dòng hàng số lượng.

CREATE TABLE `ReturnBulkEntries` (
    `BulkEntryID` bigint NOT NULL,
    `SaleLineID` bigint NOT NULL,
    PRIMARY KEY (`BulkEntryID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bút toán nhập lại đúng máy đã giao.

CREATE TABLE `ReturnDeviceEntries` (
    `DeviceEntryID` bigint NOT NULL,
    `SaleLineID` bigint NOT NULL,
    PRIMARY KEY (`DeviceEntryID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Danh mục công sửa và kiểm tra; giá mặc định chỉ là gợi ý.

CREATE TABLE `Services` (
    `ServiceID` bigint AUTO_INCREMENT NOT NULL,
    `ServiceCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `SuggestedPrice` decimal(19,2) NOT NULL,
    `DefaultWarrantyDays` int NOT NULL,
    PRIMARY KEY (`ServiceID`),
    CONSTRAINT `UQ_Services_1` UNIQUE (`ServiceCode`),
    CONSTRAINT `CK_Services_1` CHECK (`DefaultWarrantyDays` >= 0),
    CONSTRAINT `CK_Services_2` CHECK (`SuggestedPrice` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Đăng ký online trước khi nhận máy. Không tạo tồn kho, không bắt buộc đã có hồ sơ khách.

CREATE TABLE `RepairRequests` (
    `RequestID` bigint AUTO_INCREMENT NOT NULL,
    `RequestCode` varchar(40) NOT NULL,
    `CustomerID` bigint NULL,
    `ContactName` varchar(180) NOT NULL,
    `ContactPhone` varchar(25) NOT NULL,
    `DeviceAndProblem` varchar(2000) NOT NULL,
    `PreferredAt` datetime(3) NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'NEW',
    `CreatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (`RequestID`),
    CONSTRAINT `UQ_RepairRequests_1` UNIQUE (`RequestCode`),
    CONSTRAINT `CK_RepairRequests_1` CHECK (`Status` IN ('NEW', 'CONTACTED', 'ACCEPTED', 'CANCELLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mỗi phiếu nhận đúng một máy, một người gửi; cùng máy có nhiều lần sửa theo thời gian.

CREATE TABLE `RepairTickets` (
    `RepairTicketID` bigint AUTO_INCREMENT NOT NULL,
    `TicketCode` varchar(40) NOT NULL,
    `DeviceID` bigint NOT NULL,
    `CustomerID` bigint NOT NULL,
    `RequestID` bigint NULL,
    `AssignedTechnicianID` bigint NULL,
    `ReceivedBy` bigint NOT NULL,
    `ReceivedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `PromisedAt` datetime(3) NULL,
    `ClosedAt` datetime(3) NULL,
    `ReportedProblem` varchar(2000) NOT NULL,
    `IntakeCondition` varchar(2000) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'RECEIVED',
    `TrackingTokenHash` binary(32) NOT NULL,
    `Version` binary(8) NOT NULL DEFAULT X'0000000000000001',
    PRIMARY KEY (`RepairTicketID`),
    CONSTRAINT `UQ_RepairTickets_1` UNIQUE (`TicketCode`),
    CONSTRAINT `UQ_RepairTickets_2` UNIQUE (`TrackingTokenHash`),
    CONSTRAINT `CK_RepairTickets_1` CHECK (`PromisedAt` IS NULL OR `PromisedAt` >= `ReceivedAt`),
    CONSTRAINT `CK_RepairTickets_2` CHECK (`ClosedAt` IS NULL OR `ClosedAt` >= `ReceivedAt`),
    CONSTRAINT `CK_RepairTickets_3` CHECK (`Status` IN ('RECEIVED', 'DIAGNOSING', 'WAITING_APPROVAL', 'REPAIRING', 'WAITING_PARTS', 'READY', 'DELIVERED', 'CANCELLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Phụ kiện khách gửi kèm; mỗi loại/mô tả là một hàng, không nhét danh sách vào phiếu.

CREATE TABLE `RepairAccessories` (
    `RepairTicketID` bigint NOT NULL,
    `ItemNo` int NOT NULL,
    `Description` varchar(250) NOT NULL,
    `Quantity` int NOT NULL,
    PRIMARY KEY (`RepairTicketID`, `ItemNo`),
    CONSTRAINT `CK_RepairAccessories_1` CHECK (`ItemNo` > 0),
    CONSTRAINT `CK_RepairAccessories_2` CHECK (`Quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lịch sử trạng thái và ghi chú gửi khách; append-only.

CREATE TABLE `RepairEvents` (
    `RepairEventID` bigint AUTO_INCREMENT NOT NULL,
    `RepairTicketID` bigint NOT NULL,
    `FromStatus` varchar(24) NULL,
    `ToStatus` varchar(24) NOT NULL,
    `Note` varchar(2000) NOT NULL,
    `IsPublic` BIT(1) NOT NULL DEFAULT 0,
    `ActorID` bigint NOT NULL,
    `OccurredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (`RepairEventID`),
    CONSTRAINT `CK_RepairEvents_1` CHECK (`FromStatus` IS NULL OR `FromStatus` IN ('RECEIVED','DIAGNOSING','WAITING_APPROVAL','REPAIRING','WAITING_PARTS','READY','DELIVERED','CANCELLED')),
    CONSTRAINT `CK_RepairEvents_2` CHECK (`ToStatus` IN ('RECEIVED', 'DIAGNOSING', 'WAITING_APPROVAL', 'REPAIRING', 'WAITING_PARTS', 'READY', 'DELIVERED', 'CANCELLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Một gói công việc/bổ sung độc lập; nhiều báo giá ACCEPTED trên cùng phiếu được cộng. Bản nháp bị thay thế phải CANCELLED, không cộng lại.

CREATE TABLE `RepairQuotes` (
    `QuoteID` bigint AUTO_INCREMENT NOT NULL,
    `RepairTicketID` bigint NOT NULL,
    `QuoteNo` int NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'DRAFT',
    `CreatedBy` bigint NOT NULL,
    `CreatedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `ValidUntil` datetime(3) NOT NULL,
    `RespondedAt` datetime(3) NULL,
    `ApprovalEvidence` varchar(1000) NULL,
    PRIMARY KEY (`QuoteID`),
    CONSTRAINT `UQ_RepairQuotes_1` UNIQUE (`RepairTicketID`, `QuoteNo`),
    CONSTRAINT `CK_RepairQuotes_1` CHECK (`QuoteNo` > 0),
    CONSTRAINT `CK_RepairQuotes_2` CHECK (`ValidUntil` > `CreatedAt`),
    CONSTRAINT `CK_RepairQuotes_3` CHECK (`Status` NOT IN ('ACCEPTED','REJECTED') OR (`RespondedAt` IS NOT NULL AND `ApprovalEvidence` IS NOT NULL)),
    CONSTRAINT `CK_RepairQuotes_4` CHECK (`RespondedAt` IS NULL OR `RespondedAt` >= `CreatedAt`),
    CONSTRAINT `CK_RepairQuotes_5` CHECK (`Status` IN ('DRAFT', 'SENT', 'ACCEPTED', 'REJECTED', 'CANCELLED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dòng công hoặc linh kiện, có đúng một loại con. Không lưu TicketID vì QuoteID đã suy ra phiếu.

CREATE TABLE `QuoteItems` (
    `QuoteItemID` bigint AUTO_INCREMENT NOT NULL,
    `QuoteID` bigint NOT NULL,
    `LineNo` int NOT NULL,
    `DescriptionSnapshot` varchar(250) NOT NULL,
    `Quantity` int NOT NULL,
    `UnitPrice` decimal(19,2) NOT NULL,
    `DiscountAmount` decimal(19,2) NOT NULL DEFAULT 0,
    `TaxRate` decimal(5,2) NOT NULL DEFAULT 0,
    `WarrantyDaysSnapshot` int NOT NULL,
    PRIMARY KEY (`QuoteItemID`),
    CONSTRAINT `UQ_QuoteItems_1` UNIQUE (`QuoteID`, `LineNo`),
    CONSTRAINT `CK_QuoteItems_1` CHECK (`LineNo` > 0),
    CONSTRAINT `CK_QuoteItems_2` CHECK (`TaxRate` BETWEEN 0 AND 100),
    CONSTRAINT `CK_QuoteItems_3` CHECK (`WarrantyDaysSnapshot` >= 0),
    CONSTRAINT `CK_QuoteItems_4` CHECK (`DiscountAmount` <= `Quantity` * `UnitPrice`),
    CONSTRAINT `CK_QuoteItems_5` CHECK (`Quantity` > 0),
    CONSTRAINT `CK_QuoteItems_6` CHECK (`UnitPrice` >= 0),
    CONSTRAINT `CK_QuoteItems_7` CHECK (`DiscountAmount` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Loại con linh kiện được khách chấp thuận; chỉ ra SKU cần lắp.

CREATE TABLE `QuotePartItems` (
    `QuoteItemID` bigint NOT NULL,
    `ProductID` bigint NOT NULL,
    PRIMARY KEY (`QuoteItemID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Loại con công sửa/kiểm tra.

CREATE TABLE `QuoteServiceItems` (
    `QuoteItemID` bigint NOT NULL,
    `ServiceID` bigint NOT NULL,
    PRIMARY KEY (`QuoteItemID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lịch sử công việc kỹ thuật và thời gian; một phiếu có nhiều lần thực hiện.

CREATE TABLE `RepairWorkLogs` (
    `WorkLogID` bigint AUTO_INCREMENT NOT NULL,
    `RepairTicketID` bigint NOT NULL,
    `TechnicianID` bigint NOT NULL,
    `StartedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `FinishedAt` datetime(3) NULL,
    `WorkDescription` varchar(2000) NOT NULL,
    PRIMARY KEY (`WorkLogID`),
    CONSTRAINT `CK_RepairWorkLogs_1` CHECK (`FinishedAt` IS NULL OR `FinishedAt` >= `StartedAt`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Lần sử dụng thực tế của dòng linh kiện đã duyệt; không lặp ProductID hoặc TicketID.

CREATE TABLE `RepairPartUsages` (
    `PartUsageID` bigint AUTO_INCREMENT NOT NULL,
    `QuoteItemID` bigint NOT NULL,
    `Quantity` int NOT NULL,
    `UsedBy` bigint NOT NULL,
    `UsedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (`PartUsageID`),
    CONSTRAINT `CK_RepairPartUsages_1` CHECK (`Quantity` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bút toán xuất linh kiện BULK cho lần sử dụng; có thể lấy nhiều vị trí kho.

CREATE TABLE `RepairBulkIssues` (
    `BulkEntryID` bigint NOT NULL,
    `PartUsageID` bigint NOT NULL,
    PRIMARY KEY (`BulkEntryID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bút toán xuất linh kiện SERIALIZED cho lần sử dụng (SSD/RAM quản lý từng chiếc nếu cần).

CREATE TABLE `RepairDeviceIssues` (
    `DeviceEntryID` bigint NOT NULL,
    `PartUsageID` bigint NOT NULL,
    PRIMARY KEY (`DeviceEntryID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chính sách tái sử dụng; nội dung đã cam kết được chụp lại trên giấy bảo hành.

CREATE TABLE `WarrantyPolicies` (
    `PolicyID` bigint AUTO_INCREMENT NOT NULL,
    `PolicyCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    `Terms` varchar(2000) NOT NULL,
    `IsActive` BIT(1) NOT NULL DEFAULT 1,
    PRIMARY KEY (`PolicyID`),
    CONSTRAINT `UQ_WarrantyPolicies_1` UNIQUE (`PolicyCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chứng nhận bảo hành cho dòng bán hoặc dòng công/linh kiện sửa, có đúng một nguồn. Không lặp CustomerID/DeviceID suy ra từ nguồn.

CREATE TABLE `Warranties` (
    `WarrantyID` bigint AUTO_INCREMENT NOT NULL,
    `WarrantyCode` varchar(40) NOT NULL,
    `PolicyID` bigint NOT NULL,
    `StartAt` datetime(3) NOT NULL,
    `EndAt` datetime(3) NOT NULL,
    `TermsSnapshot` varchar(2000) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'ACTIVE',
    `TrackingTokenHash` binary(32) NOT NULL,
    PRIMARY KEY (`WarrantyID`),
    CONSTRAINT `UQ_Warranties_1` UNIQUE (`WarrantyCode`),
    CONSTRAINT `UQ_Warranties_2` UNIQUE (`TrackingTokenHash`),
    CONSTRAINT `CK_Warranties_1` CHECK (`EndAt` > `StartAt`),
    CONSTRAINT `CK_Warranties_2` CHECK (`Status` IN ('ACTIVE', 'VOID'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nguồn bảo hành dòng bán; tối đa một giấy trên một dòng. Hàng BULK được xác minh bằng đơn và số lượng.

CREATE TABLE `SaleWarranties` (
    `WarrantyID` bigint NOT NULL,
    `SaleLineID` bigint NOT NULL,
    PRIMARY KEY (`WarrantyID`),
    CONSTRAINT `UQ_SaleWarranties_1` UNIQUE (`SaleLineID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nguồn bảo hành dòng báo giá đã duyệt và hoàn thành.

CREATE TABLE `RepairWarranties` (
    `WarrantyID` bigint NOT NULL,
    `QuoteItemID` bigint NOT NULL,
    PRIMARY KEY (`WarrantyID`),
    CONSTRAINT `UQ_RepairWarranties_1` UNIQUE (`QuoteItemID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Yêu cầu bảo hành; mỗi lần yêu cầu riêng, có thể liên kết phiếu sửa mới.

CREATE TABLE `WarrantyClaims` (
    `ClaimID` bigint AUTO_INCREMENT NOT NULL,
    `ClaimCode` varchar(40) NOT NULL,
    `WarrantyID` bigint NOT NULL,
    `ClaimQuantity` int NOT NULL,
    `ClaimedAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `ReportedProblem` varchar(2000) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'OPEN',
    `Resolution` varchar(2000) NULL,
    PRIMARY KEY (`ClaimID`),
    CONSTRAINT `UQ_WarrantyClaims_1` UNIQUE (`ClaimCode`),
    CONSTRAINT `CK_WarrantyClaims_1` CHECK (`ClaimQuantity` > 0),
    CONSTRAINT `CK_WarrantyClaims_2` CHECK (`Status` IN ('OPEN', 'INSPECTING', 'APPROVED', 'REJECTED', 'RESOLVED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Liên kết một yêu cầu bảo hành với một phiếu sửa thực hiện bảo hành.

CREATE TABLE `WarrantyClaimRepairs` (
    `ClaimID` bigint NOT NULL,
    `RepairTicketID` bigint NOT NULL,
    PRIMARY KEY (`ClaimID`),
    CONSTRAINT `UQ_WarrantyClaimRepairs_1` UNIQUE (`RepairTicketID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Một lần thu/hoàn cho đúng một đơn bán HOẶC một phiếu sửa. Hỗ trợ đặt cọc và thanh toán nhiều lần.

CREATE TABLE `Payments` (
    `PaymentID` bigint AUTO_INCREMENT NOT NULL,
    `PaymentCode` varchar(40) NOT NULL,
    `OrderID` bigint NULL,
    `RepairTicketID` bigint NULL,
    `Direction` varchar(24) NOT NULL,
    `Amount` decimal(19,2) NOT NULL,
    `Method` varchar(24) NOT NULL,
    `Status` varchar(24) NOT NULL DEFAULT 'PENDING',
    `ProviderReference` varchar(150) NULL,
    `IdempotencyKey` varchar(100) NOT NULL,
    `OccurredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `RecordedBy` bigint NULL,
    CONSTRAINT CK_W22_Payments_IdempotencyKey_NotBlank CHECK (CHAR_LENGTH(TRIM(IdempotencyKey)) > 0),
    PRIMARY KEY (`PaymentID`),
    CONSTRAINT `UQ_Payments_1` UNIQUE (`PaymentCode`),
    CONSTRAINT `UQ_Payments_2` UNIQUE (`IdempotencyKey`),
    CONSTRAINT `CK_Payments_1` CHECK (`Amount` > 0),
    CONSTRAINT `CK_Payments_2` CHECK ((`OrderID` IS NOT NULL AND `RepairTicketID` IS NULL) OR (`OrderID` IS NULL AND `RepairTicketID` IS NOT NULL)),
    CONSTRAINT `CK_Payments_3` CHECK (`Direction` IN ('IN', 'OUT')),
    CONSTRAINT `CK_Payments_4` CHECK (`Amount` >= 0),
    CONSTRAINT `CK_Payments_5` CHECK (`Method` IN ('CASH', 'BANK_TRANSFER', 'GATEWAY')),
    CONSTRAINT `CK_Payments_6` CHECK (`Status` IN ('PENDING', 'SUCCEEDED', 'FAILED'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Mỗi lần hoàn tham chiếu một lần thu gốc; tổng hoàn không được vượt thu.

CREATE TABLE `PaymentRefunds` (
    `RefundPaymentID` bigint NOT NULL,
    `OriginalPaymentID` bigint NOT NULL,
    PRIMARY KEY (`RefundPaymentID`),
    CONSTRAINT `CK_PaymentRefunds_1` CHECK (`RefundPaymentID` <> `OriginalPaymentID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Phân loại chi phí vận hành; không ghi trùng giá nhập hàng vào chi phí để tính lãi.

CREATE TABLE `ExpenseCategories` (
    `ExpenseCategoryID` bigint AUTO_INCREMENT NOT NULL,
    `ExpenseCategoryCode` varchar(40) NOT NULL,
    `Name` varchar(180) NOT NULL,
    PRIMARY KEY (`ExpenseCategoryID`),
    CONSTRAINT `UQ_ExpenseCategories_1` UNIQUE (`ExpenseCategoryCode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Chi phí điện nước, vận chuyển, thuê mặt bằng… ngoài sổ giá vốn nhập/xuất.

CREATE TABLE `Expenses` (
    `ExpenseID` bigint AUTO_INCREMENT NOT NULL,
    `ExpenseCode` varchar(40) NOT NULL,
    `ExpenseCategoryID` bigint NOT NULL,
    `Amount` decimal(19,2) NOT NULL,
    `OccurredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    `Description` varchar(2000) NOT NULL,
    `RecordedBy` bigint NOT NULL,
    PRIMARY KEY (`ExpenseID`),
    CONSTRAINT `UQ_Expenses_1` UNIQUE (`ExpenseCode`),
    CONSTRAINT `CK_Expenses_1` CHECK (`Amount` > 0),
    CONSTRAINT `CK_Expenses_2` CHECK (`Amount` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Nhật ký thao tác append-only. EntityType/EntityKey là nhãn bằng chứng, KHÔNG phải liên kết nghiệp vụ hoặc FK đa hình.

CREATE TABLE `AuditLogs` (
    `AuditID` bigint AUTO_INCREMENT NOT NULL,
    `ActorID` bigint NULL,
    `Action` varchar(60) NOT NULL,
    `EntityType` varchar(60) NOT NULL,
    `EntityKey` varchar(100) NOT NULL,
    `Summary` varchar(2000) NOT NULL,
    `OccurredAt` datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (`AuditID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
ALTER TABLE `UserRoles` ADD CONSTRAINT `FK_UserRoles_UserID` FOREIGN KEY (`UserID`) REFERENCES `Users` (`UserID`);
ALTER TABLE `UserRoles` ADD CONSTRAINT `FK_UserRoles_RoleID` FOREIGN KEY (`RoleID`) REFERENCES `Roles` (`RoleID`);
ALTER TABLE `RolePermissions` ADD CONSTRAINT `FK_RolePermissions_RoleID` FOREIGN KEY (`RoleID`) REFERENCES `Roles` (`RoleID`);
ALTER TABLE `RolePermissions` ADD CONSTRAINT `FK_RolePermissions_PermissionID` FOREIGN KEY (`PermissionID`) REFERENCES `Permissions` (`PermissionID`);
ALTER TABLE `Customers` ADD CONSTRAINT `FK_Customers_UserID` FOREIGN KEY (`UserID`) REFERENCES `Users` (`UserID`);

CREATE UNIQUE INDEX `UX_Customers_1` ON `Customers` (`UserID`);
ALTER TABLE `CustomerAddresses` ADD CONSTRAINT `FK_CustomerAddresses_CustomerID` FOREIGN KEY (`CustomerID`) REFERENCES `Customers` (`CustomerID`);
ALTER TABLE CustomerAddresses ADD DefaultForCustomer bigint GENERATED ALWAYS AS (IF(IsDefault=1, CustomerID, NULL)) STORED;
CREATE UNIQUE INDEX UX_CustomerAddresses_1 ON CustomerAddresses (DefaultForCustomer);
ALTER TABLE `Categories` ADD CONSTRAINT `FK_Categories_ParentCategoryID` FOREIGN KEY (`ParentCategoryID`) REFERENCES `Categories` (`CategoryID`);
ALTER TABLE `Products` ADD CONSTRAINT `FK_Products_CategoryID` FOREIGN KEY (`CategoryID`) REFERENCES `Categories` (`CategoryID`);
ALTER TABLE `Products` ADD CONSTRAINT `FK_Products_BrandID` FOREIGN KEY (`BrandID`) REFERENCES `Brands` (`BrandID`);
ALTER TABLE `Products` ADD CONSTRAINT `FK_Products_UnitID` FOREIGN KEY (`UnitID`) REFERENCES `Units` (`UnitID`);
ALTER TABLE `ProductImages` ADD CONSTRAINT `FK_ProductImages_ProductID` FOREIGN KEY (`ProductID`) REFERENCES `Products` (`ProductID`);
ALTER TABLE `ProductAttributeValues` ADD CONSTRAINT `FK_ProductAttributeValues_ProductID` FOREIGN KEY (`ProductID`) REFERENCES `Products` (`ProductID`);
ALTER TABLE `ProductAttributeValues` ADD CONSTRAINT `FK_ProductAttributeValues_AttributeID` FOREIGN KEY (`AttributeID`) REFERENCES `AttributeDefinitions` (`AttributeID`);
ALTER TABLE `Devices` ADD CONSTRAINT `FK_Devices_ProductID` FOREIGN KEY (`ProductID`) REFERENCES `Products` (`ProductID`);
ALTER TABLE `Devices` ADD CONSTRAINT `FK_Devices_OwnerCustomerID` FOREIGN KEY (`OwnerCustomerID`) REFERENCES `Customers` (`CustomerID`);
ALTER TABLE `DeviceImages` ADD CONSTRAINT `FK_DeviceImages_DeviceID` FOREIGN KEY (`DeviceID`) REFERENCES `Devices` (`DeviceID`);
ALTER TABLE `DeviceChecks` ADD CONSTRAINT `FK_DeviceChecks_DeviceID` FOREIGN KEY (`DeviceID`) REFERENCES `Devices` (`DeviceID`);
ALTER TABLE `DeviceChecks` ADD CONSTRAINT `FK_DeviceChecks_CheckedBy` FOREIGN KEY (`CheckedBy`) REFERENCES `Users` (`UserID`);
ALTER TABLE `InventoryDocuments` ADD CONSTRAINT `FK_InventoryDocuments_CreatedBy` FOREIGN KEY (`CreatedBy`) REFERENCES `Users` (`UserID`);
ALTER TABLE `PurchaseReceipts` ADD CONSTRAINT `FK_PurchaseReceipts_InventoryDocID` FOREIGN KEY (`InventoryDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `PurchaseReceipts` ADD CONSTRAINT `FK_PurchaseReceipts_SupplierID` FOREIGN KEY (`SupplierID`) REFERENCES `Suppliers` (`SupplierID`);
ALTER TABLE `BulkStockEntries` ADD CONSTRAINT `FK_BulkStockEntries_InventoryDocID` FOREIGN KEY (`InventoryDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `BulkStockEntries` ADD CONSTRAINT `FK_BulkStockEntries_ProductID` FOREIGN KEY (`ProductID`) REFERENCES `Products` (`ProductID`);
ALTER TABLE `BulkStockEntries` ADD CONSTRAINT `FK_BulkStockEntries_LocationID` FOREIGN KEY (`LocationID`) REFERENCES `StockLocations` (`LocationID`);
ALTER TABLE `DeviceStockEntries` ADD CONSTRAINT `FK_DeviceStockEntries_InventoryDocID` FOREIGN KEY (`InventoryDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `DeviceStockEntries` ADD CONSTRAINT `FK_DeviceStockEntries_DeviceID` FOREIGN KEY (`DeviceID`) REFERENCES `Devices` (`DeviceID`);
ALTER TABLE `DeviceStockEntries` ADD CONSTRAINT `FK_DeviceStockEntries_FromLocationID` FOREIGN KEY (`FromLocationID`) REFERENCES `StockLocations` (`LocationID`);
ALTER TABLE `DeviceStockEntries` ADD CONSTRAINT `FK_DeviceStockEntries_ToLocationID` FOREIGN KEY (`ToLocationID`) REFERENCES `StockLocations` (`LocationID`);
ALTER TABLE `InventoryReversals` ADD CONSTRAINT `FK_InventoryReversals_OriginalDocID` FOREIGN KEY (`OriginalDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `InventoryReversals` ADD CONSTRAINT `FK_InventoryReversals_ReversalDocID` FOREIGN KEY (`ReversalDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `SalesOrders` ADD CONSTRAINT `FK_SalesOrders_CustomerID` FOREIGN KEY (`CustomerID`) REFERENCES `Customers` (`CustomerID`);
ALTER TABLE `SalesOrders` ADD CONSTRAINT `FK_SalesOrders_CreatedBy` FOREIGN KEY (`CreatedBy`) REFERENCES `Users` (`UserID`);
ALTER TABLE `OrderShipping` ADD CONSTRAINT `FK_OrderShipping_OrderID` FOREIGN KEY (`OrderID`) REFERENCES `SalesOrders` (`OrderID`);
ALTER TABLE `SalesLines` ADD CONSTRAINT `FK_SalesLines_OrderID` FOREIGN KEY (`OrderID`) REFERENCES `SalesOrders` (`OrderID`);
ALTER TABLE `BulkSaleLines` ADD CONSTRAINT `FK_BulkSaleLines_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `SalesLines` (`SaleLineID`);
ALTER TABLE `BulkSaleLines` ADD CONSTRAINT `FK_BulkSaleLines_ProductID` FOREIGN KEY (`ProductID`) REFERENCES `Products` (`ProductID`);
ALTER TABLE `DeviceSaleLines` ADD CONSTRAINT `FK_DeviceSaleLines_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `SalesLines` (`SaleLineID`);
ALTER TABLE `DeviceSaleLines` ADD CONSTRAINT `FK_DeviceSaleLines_DeviceID` FOREIGN KEY (`DeviceID`) REFERENCES `Devices` (`DeviceID`);
ALTER TABLE `BulkReservations` ADD CONSTRAINT `FK_BulkReservations_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `BulkSaleLines` (`SaleLineID`);
ALTER TABLE `BulkReservations` ADD CONSTRAINT `FK_BulkReservations_LocationID` FOREIGN KEY (`LocationID`) REFERENCES `StockLocations` (`LocationID`);
ALTER TABLE `DeviceReservations` ADD CONSTRAINT `FK_DeviceReservations_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `DeviceSaleLines` (`SaleLineID`);
ALTER TABLE DeviceReservations ADD ActiveSaleLine bigint GENERATED ALWAYS AS (IF(Status='ACTIVE', SaleLineID, NULL)) STORED;
CREATE UNIQUE INDEX UX_DeviceReservations_1 ON DeviceReservations (ActiveSaleLine);
ALTER TABLE `ActiveDeviceReservations` ADD CONSTRAINT `FK_ActiveDeviceReservations_DeviceID` FOREIGN KEY (`DeviceID`) REFERENCES `Devices` (`DeviceID`);
ALTER TABLE `ActiveDeviceReservations` ADD CONSTRAINT `FK_ActiveDeviceReservations_ReservationID` FOREIGN KEY (`ReservationID`) REFERENCES `DeviceReservations` (`ReservationID`);
ALTER TABLE `SalesDeliveries` ADD CONSTRAINT `FK_SalesDeliveries_InventoryDocID` FOREIGN KEY (`InventoryDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `SalesDeliveries` ADD CONSTRAINT `FK_SalesDeliveries_OrderID` FOREIGN KEY (`OrderID`) REFERENCES `SalesOrders` (`OrderID`);
ALTER TABLE `SaleBulkIssues` ADD CONSTRAINT `FK_SaleBulkIssues_BulkEntryID` FOREIGN KEY (`BulkEntryID`) REFERENCES `BulkStockEntries` (`BulkEntryID`);
ALTER TABLE `SaleBulkIssues` ADD CONSTRAINT `FK_SaleBulkIssues_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `BulkSaleLines` (`SaleLineID`);
ALTER TABLE `SaleDeviceIssues` ADD CONSTRAINT `FK_SaleDeviceIssues_DeviceEntryID` FOREIGN KEY (`DeviceEntryID`) REFERENCES `DeviceStockEntries` (`DeviceEntryID`);
ALTER TABLE `SaleDeviceIssues` ADD CONSTRAINT `FK_SaleDeviceIssues_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `DeviceSaleLines` (`SaleLineID`);
ALTER TABLE `SalesReturns` ADD CONSTRAINT `FK_SalesReturns_InventoryDocID` FOREIGN KEY (`InventoryDocID`) REFERENCES `InventoryDocuments` (`InventoryDocID`);
ALTER TABLE `SalesReturns` ADD CONSTRAINT `FK_SalesReturns_OrderID` FOREIGN KEY (`OrderID`) REFERENCES `SalesOrders` (`OrderID`);
ALTER TABLE `ReturnBulkEntries` ADD CONSTRAINT `FK_ReturnBulkEntries_BulkEntryID` FOREIGN KEY (`BulkEntryID`) REFERENCES `BulkStockEntries` (`BulkEntryID`);
ALTER TABLE `ReturnBulkEntries` ADD CONSTRAINT `FK_ReturnBulkEntries_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `BulkSaleLines` (`SaleLineID`);
ALTER TABLE `ReturnDeviceEntries` ADD CONSTRAINT `FK_ReturnDeviceEntries_DeviceEntryID` FOREIGN KEY (`DeviceEntryID`) REFERENCES `DeviceStockEntries` (`DeviceEntryID`);
ALTER TABLE `ReturnDeviceEntries` ADD CONSTRAINT `FK_ReturnDeviceEntries_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `DeviceSaleLines` (`SaleLineID`);
ALTER TABLE `RepairRequests` ADD CONSTRAINT `FK_RepairRequests_CustomerID` FOREIGN KEY (`CustomerID`) REFERENCES `Customers` (`CustomerID`);
ALTER TABLE `RepairTickets` ADD CONSTRAINT `FK_RepairTickets_DeviceID` FOREIGN KEY (`DeviceID`) REFERENCES `Devices` (`DeviceID`);
ALTER TABLE `RepairTickets` ADD CONSTRAINT `FK_RepairTickets_CustomerID` FOREIGN KEY (`CustomerID`) REFERENCES `Customers` (`CustomerID`);
ALTER TABLE `RepairTickets` ADD CONSTRAINT `FK_RepairTickets_RequestID` FOREIGN KEY (`RequestID`) REFERENCES `RepairRequests` (`RequestID`);
ALTER TABLE `RepairTickets` ADD CONSTRAINT `FK_RepairTickets_AssignedTechnicianID` FOREIGN KEY (`AssignedTechnicianID`) REFERENCES `Users` (`UserID`);
ALTER TABLE `RepairTickets` ADD CONSTRAINT `FK_RepairTickets_ReceivedBy` FOREIGN KEY (`ReceivedBy`) REFERENCES `Users` (`UserID`);

CREATE UNIQUE INDEX `UX_RepairTickets_1` ON `RepairTickets` (`RequestID`);
ALTER TABLE `RepairAccessories` ADD CONSTRAINT `FK_RepairAccessories_RepairTicketID` FOREIGN KEY (`RepairTicketID`) REFERENCES `RepairTickets` (`RepairTicketID`);
ALTER TABLE `RepairEvents` ADD CONSTRAINT `FK_RepairEvents_RepairTicketID` FOREIGN KEY (`RepairTicketID`) REFERENCES `RepairTickets` (`RepairTicketID`);
ALTER TABLE `RepairEvents` ADD CONSTRAINT `FK_RepairEvents_ActorID` FOREIGN KEY (`ActorID`) REFERENCES `Users` (`UserID`);
ALTER TABLE `RepairQuotes` ADD CONSTRAINT `FK_RepairQuotes_RepairTicketID` FOREIGN KEY (`RepairTicketID`) REFERENCES `RepairTickets` (`RepairTicketID`);
ALTER TABLE `RepairQuotes` ADD CONSTRAINT `FK_RepairQuotes_CreatedBy` FOREIGN KEY (`CreatedBy`) REFERENCES `Users` (`UserID`);
ALTER TABLE `QuoteItems` ADD CONSTRAINT `FK_QuoteItems_QuoteID` FOREIGN KEY (`QuoteID`) REFERENCES `RepairQuotes` (`QuoteID`);
ALTER TABLE `QuotePartItems` ADD CONSTRAINT `FK_QuotePartItems_QuoteItemID` FOREIGN KEY (`QuoteItemID`) REFERENCES `QuoteItems` (`QuoteItemID`);
ALTER TABLE `QuotePartItems` ADD CONSTRAINT `FK_QuotePartItems_ProductID` FOREIGN KEY (`ProductID`) REFERENCES `Products` (`ProductID`);
ALTER TABLE `QuoteServiceItems` ADD CONSTRAINT `FK_QuoteServiceItems_QuoteItemID` FOREIGN KEY (`QuoteItemID`) REFERENCES `QuoteItems` (`QuoteItemID`);
ALTER TABLE `QuoteServiceItems` ADD CONSTRAINT `FK_QuoteServiceItems_ServiceID` FOREIGN KEY (`ServiceID`) REFERENCES `Services` (`ServiceID`);
ALTER TABLE `RepairWorkLogs` ADD CONSTRAINT `FK_RepairWorkLogs_RepairTicketID` FOREIGN KEY (`RepairTicketID`) REFERENCES `RepairTickets` (`RepairTicketID`);
ALTER TABLE `RepairWorkLogs` ADD CONSTRAINT `FK_RepairWorkLogs_TechnicianID` FOREIGN KEY (`TechnicianID`) REFERENCES `Users` (`UserID`);
ALTER TABLE `RepairPartUsages` ADD CONSTRAINT `FK_RepairPartUsages_QuoteItemID` FOREIGN KEY (`QuoteItemID`) REFERENCES `QuotePartItems` (`QuoteItemID`);
ALTER TABLE `RepairPartUsages` ADD CONSTRAINT `FK_RepairPartUsages_UsedBy` FOREIGN KEY (`UsedBy`) REFERENCES `Users` (`UserID`);
ALTER TABLE `RepairBulkIssues` ADD CONSTRAINT `FK_RepairBulkIssues_BulkEntryID` FOREIGN KEY (`BulkEntryID`) REFERENCES `BulkStockEntries` (`BulkEntryID`);
ALTER TABLE `RepairBulkIssues` ADD CONSTRAINT `FK_RepairBulkIssues_PartUsageID` FOREIGN KEY (`PartUsageID`) REFERENCES `RepairPartUsages` (`PartUsageID`);
ALTER TABLE `RepairDeviceIssues` ADD CONSTRAINT `FK_RepairDeviceIssues_DeviceEntryID` FOREIGN KEY (`DeviceEntryID`) REFERENCES `DeviceStockEntries` (`DeviceEntryID`);
ALTER TABLE `RepairDeviceIssues` ADD CONSTRAINT `FK_RepairDeviceIssues_PartUsageID` FOREIGN KEY (`PartUsageID`) REFERENCES `RepairPartUsages` (`PartUsageID`);
ALTER TABLE `Warranties` ADD CONSTRAINT `FK_Warranties_PolicyID` FOREIGN KEY (`PolicyID`) REFERENCES `WarrantyPolicies` (`PolicyID`);
ALTER TABLE `SaleWarranties` ADD CONSTRAINT `FK_SaleWarranties_WarrantyID` FOREIGN KEY (`WarrantyID`) REFERENCES `Warranties` (`WarrantyID`);
ALTER TABLE `SaleWarranties` ADD CONSTRAINT `FK_SaleWarranties_SaleLineID` FOREIGN KEY (`SaleLineID`) REFERENCES `SalesLines` (`SaleLineID`);
ALTER TABLE `RepairWarranties` ADD CONSTRAINT `FK_RepairWarranties_WarrantyID` FOREIGN KEY (`WarrantyID`) REFERENCES `Warranties` (`WarrantyID`);
ALTER TABLE `RepairWarranties` ADD CONSTRAINT `FK_RepairWarranties_QuoteItemID` FOREIGN KEY (`QuoteItemID`) REFERENCES `QuoteItems` (`QuoteItemID`);
ALTER TABLE `WarrantyClaims` ADD CONSTRAINT `FK_WarrantyClaims_WarrantyID` FOREIGN KEY (`WarrantyID`) REFERENCES `Warranties` (`WarrantyID`);
ALTER TABLE `WarrantyClaimRepairs` ADD CONSTRAINT `FK_WarrantyClaimRepairs_ClaimID` FOREIGN KEY (`ClaimID`) REFERENCES `WarrantyClaims` (`ClaimID`);
ALTER TABLE `WarrantyClaimRepairs` ADD CONSTRAINT `FK_WarrantyClaimRepairs_RepairTicketID` FOREIGN KEY (`RepairTicketID`) REFERENCES `RepairTickets` (`RepairTicketID`);
ALTER TABLE `Payments` ADD CONSTRAINT `FK_Payments_OrderID` FOREIGN KEY (`OrderID`) REFERENCES `SalesOrders` (`OrderID`);
ALTER TABLE `Payments` ADD CONSTRAINT `FK_Payments_RepairTicketID` FOREIGN KEY (`RepairTicketID`) REFERENCES `RepairTickets` (`RepairTicketID`);
ALTER TABLE `Payments` ADD CONSTRAINT `FK_Payments_RecordedBy` FOREIGN KEY (`RecordedBy`) REFERENCES `Users` (`UserID`);

CREATE UNIQUE INDEX `UX_Payments_1` ON `Payments` (`ProviderReference`);
ALTER TABLE `PaymentRefunds` ADD CONSTRAINT `FK_PaymentRefunds_RefundPaymentID` FOREIGN KEY (`RefundPaymentID`) REFERENCES `Payments` (`PaymentID`);
ALTER TABLE `PaymentRefunds` ADD CONSTRAINT `FK_PaymentRefunds_OriginalPaymentID` FOREIGN KEY (`OriginalPaymentID`) REFERENCES `Payments` (`PaymentID`);
ALTER TABLE `Expenses` ADD CONSTRAINT `FK_Expenses_ExpenseCategoryID` FOREIGN KEY (`ExpenseCategoryID`) REFERENCES `ExpenseCategories` (`ExpenseCategoryID`);
ALTER TABLE `Expenses` ADD CONSTRAINT `FK_Expenses_RecordedBy` FOREIGN KEY (`RecordedBy`) REFERENCES `Users` (`UserID`);
ALTER TABLE `AuditLogs` ADD CONSTRAINT `FK_AuditLogs_ActorID` FOREIGN KEY (`ActorID`) REFERENCES `Users` (`UserID`);

-- Các view tính toán, không phải dữ liệu nguồn.

CREATE SQL SECURITY INVOKER VIEW vBulkOnHand AS
SELECT e.ProductID,e.LocationID,SUM(CAST(e.Delta AS SIGNED)) AS OnHand
FROM BulkStockEntries e JOIN InventoryDocuments d ON d.InventoryDocID=e.InventoryDocID
WHERE d.Status='POSTED' GROUP BY e.ProductID,e.LocationID;

CREATE SQL SECURITY INVOKER VIEW vBulkAvailable AS
WITH r AS (
 SELECT l.ProductID,r.LocationID,SUM(CAST(r.Quantity AS SIGNED)) Reserved
 FROM BulkReservations r JOIN BulkSaleLines l ON l.SaleLineID=r.SaleLineID
 WHERE r.Status='ACTIVE' AND r.ExpiresAt>UTC_TIMESTAMP(3)
 GROUP BY l.ProductID,r.LocationID
), k AS (
 SELECT ProductID,LocationID FROM vBulkOnHand
 UNION SELECT ProductID,LocationID FROM r
)
SELECT k.ProductID,k.LocationID,COALESCE(h.OnHand,0) OnHand,
 COALESCE(r.Reserved,0) Reserved,COALESCE(h.OnHand,0)-COALESCE(r.Reserved,0) Available
FROM k LEFT JOIN vBulkOnHand h ON h.ProductID=k.ProductID AND h.LocationID=k.LocationID
LEFT JOIN r ON r.ProductID=k.ProductID AND r.LocationID=k.LocationID;

CREATE SQL SECURITY INVOKER VIEW vSaleLineAmounts AS
SELECT s.SaleLineID,s.OrderID,COALESCE(b.Quantity,1) Quantity,
 CAST(COALESCE(b.Quantity,1)*s.UnitPrice-s.DiscountAmount AS decimal(19,2)) NetAmount,
 CAST(ROUND((COALESCE(b.Quantity,1)*s.UnitPrice-s.DiscountAmount)*s.TaxRate/100,2) AS decimal(19,2)) TaxAmount
FROM SalesLines s LEFT JOIN BulkSaleLines b ON b.SaleLineID=s.SaleLineID;

CREATE SQL SECURITY INVOKER VIEW vPaymentBalances AS
SELECT OrderID,RepairTicketID,
 SUM(CASE WHEN Direction='IN' THEN Amount ELSE -Amount END) AS NetCollected
FROM Payments WHERE Status='SUCCEEDED' GROUP BY OrderID,RepairTicketID;

CREATE TABLE DeviceAttributeValues (
    DeviceID bigint NOT NULL,
    AttributeID bigint NOT NULL,
    ValueText varchar(250) NOT NULL,
    PRIMARY KEY(DeviceID,AttributeID),
    CONSTRAINT FK_DeviceAttributes_Device FOREIGN KEY(DeviceID) REFERENCES Devices(DeviceID),
    CONSTRAINT FK_DeviceAttributes_Definition FOREIGN KEY(AttributeID) REFERENCES AttributeDefinitions(AttributeID),
    CONSTRAINT CK_DeviceAttributes_NotBlank CHECK(CHAR_LENGTH(LTRIM(RTRIM(ValueText)))>0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE SalesTrackingTokens (
    OrderID bigint NOT NULL PRIMARY KEY,
    TokenHash binary(32) NOT NULL UNIQUE,
    CONSTRAINT FK_W15_SalesTrackingTokens_Order FOREIGN KEY(OrderID) REFERENCES SalesOrders(OrderID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE SalesInventoryRequests (
    RequestKey varchar(100) NOT NULL PRIMARY KEY,
    OrderID bigint NOT NULL,
    SaleLineID bigint NOT NULL,
    OperationType varchar(24) NOT NULL CHECK(OperationType IN ('SALE_ISSUE','SALE_RETURN')),
    Quantity int NOT NULL CHECK(Quantity>0),
    LocationID bigint NOT NULL,
    InventoryDocID bigint NOT NULL UNIQUE,
    CONSTRAINT CK_W22_SalesInventoryRequests_RequestKey_NotBlank CHECK (CHAR_LENGTH(TRIM(RequestKey)) > 0),
    FOREIGN KEY (OrderID) REFERENCES SalesOrders(OrderID),
    FOREIGN KEY (SaleLineID) REFERENCES SalesLines(SaleLineID),
    FOREIGN KEY (LocationID) REFERENCES StockLocations(LocationID),
    FOREIGN KEY (InventoryDocID) REFERENCES InventoryDocuments(InventoryDocID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ProductWarrantySettings (
    ProductID bigint NOT NULL PRIMARY KEY,
    PolicyID bigint NOT NULL,
    WarrantyDays int NOT NULL CHECK (WarrantyDays BETWEEN 0 AND 3650),
    FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    FOREIGN KEY (PolicyID) REFERENCES WarrantyPolicies(PolicyID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE DeviceWarrantyOverrides (
    DeviceID bigint NOT NULL PRIMARY KEY,
    PolicyID bigint NOT NULL,
    WarrantyDays int NOT NULL CHECK (WarrantyDays BETWEEN 0 AND 3650),
    FOREIGN KEY (DeviceID) REFERENCES Devices(DeviceID),
    FOREIGN KEY (PolicyID) REFERENCES WarrantyPolicies(PolicyID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE ServiceWarrantyPolicies (
    ServiceID bigint NOT NULL PRIMARY KEY,
    PolicyID bigint NOT NULL,
    FOREIGN KEY (ServiceID) REFERENCES Services(ServiceID),
    FOREIGN KEY (PolicyID) REFERENCES WarrantyPolicies(PolicyID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE WarrantyClaimEvents (
    EventID bigint AUTO_INCREMENT NOT NULL PRIMARY KEY,
    ClaimID bigint NOT NULL,
    FromStatus varchar(24) NULL,
    ToStatus varchar(24) NOT NULL,
    Note varchar(2000) NOT NULL,
    ActorID bigint NULL,
    IsPublic BIT(1) NOT NULL DEFAULT 1,
    OccurredAt datetime(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    CONSTRAINT CK_W16_ClaimEvents_To CHECK (ToStatus IN ('OPEN','INSPECTING','APPROVED','REJECTED','RESOLVED')),
    FOREIGN KEY (ClaimID) REFERENCES WarrantyClaims(ClaimID),
    FOREIGN KEY (ActorID) REFERENCES Users(UserID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- SQL Server rowversion was compared per row, never ordered across rows.
-- Bump the 8-byte counter for each update, including same-value touches.
CREATE TRIGGER Users_RowVersion BEFORE UPDATE ON Users FOR EACH ROW
    SET NEW.Version = UNHEX(LPAD(HEX(CAST(CONV(HEX(OLD.Version),16,10) AS UNSIGNED)+1),16,'0'));
CREATE TRIGGER Devices_RowVersion BEFORE UPDATE ON Devices FOR EACH ROW
    SET NEW.Version = UNHEX(LPAD(HEX(CAST(CONV(HEX(OLD.Version),16,10) AS UNSIGNED)+1),16,'0'));
CREATE TRIGGER SalesOrders_RowVersion BEFORE UPDATE ON SalesOrders FOR EACH ROW
    SET NEW.Version = UNHEX(LPAD(HEX(CAST(CONV(HEX(OLD.Version),16,10) AS UNSIGNED)+1),16,'0'));
CREATE TRIGGER RepairTickets_RowVersion BEFORE UPDATE ON RepairTickets FOR EACH ROW
    SET NEW.Version = UNHEX(LPAD(HEX(CAST(CONV(HEX(OLD.Version),16,10) AS UNSIGNED)+1),16,'0'));

-- An AUTO_INCREMENT column cannot participate in a CHECK in MySQL.
DELIMITER //
CREATE TRIGGER Categories_ParentInsert BEFORE INSERT ON Categories FOR EACH ROW
BEGIN
    IF NEW.ParentCategoryID=NEW.CategoryID THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Category cannot be its own parent';
    END IF;
END//
CREATE TRIGGER Categories_ParentUpdate BEFORE UPDATE ON Categories FOR EACH ROW
BEGIN
    IF NEW.ParentCategoryID=NEW.CategoryID THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Category cannot be its own parent';
    END IF;
END//
DELIMITER ;
