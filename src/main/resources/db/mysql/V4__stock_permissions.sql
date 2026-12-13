-- Preserve the inventory role matrix from the original week 12 migration.
-- Keep this additive for databases initialized with the first MySQL release.
INSERT INTO RolePermissions(RoleID,PermissionID)
SELECT r.RoleID,p.PermissionID
FROM Roles r CROSS JOIN Permissions p
LEFT JOIN RolePermissions rp ON rp.RoleID=r.RoleID AND rp.PermissionID=p.PermissionID
WHERE rp.RoleID IS NULL AND (
    (r.RoleCode IN ('OWNER','INVENTORY')
        AND p.PermissionCode IN ('STOCK_READ','STOCK_RECEIVE','STOCK_ISSUE','STOCK_TRANSFER','STOCK_ADJUST'))
    OR (r.RoleCode IN ('SALES','TECHNICIAN') AND p.PermissionCode='STOCK_READ')
);
