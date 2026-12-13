package com.tivarek.database;

import com.tivarek.week11.DeviceRepository;
import com.tivarek.week12.InventoryService;
import com.tivarek.week13.StorefrontRepository;
import com.tivarek.week13.StorefrontSearch;
import com.tivarek.week17.ReportRange;
import com.tivarek.week17.ReportService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.transaction.annotation.Transactional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

/** Opt-in only: use a dedicated local *_test schema. Flyway creates its permanent test fixtures. */
@EnabledIfEnvironmentVariable(named="TIVAREK_MYSQL_TEST_URL",
    matches="jdbc:(mariadb|mysql)://(127[.]0[.]0[.]1|localhost)(:[0-9]+)?/[a-zA-Z0-9_]+_test")
@ActiveProfiles("mysql")
@SpringBootTest(properties={
    "spring.datasource.url=${TIVAREK_MYSQL_TEST_URL}",
    "spring.datasource.username=${TIVAREK_MYSQL_TEST_USER}",
    "spring.datasource.password=${TIVAREK_MYSQL_TEST_PASSWORD}",
    "tivarek.demo.enabled=false"
})
@Transactional
class MySqlIntegrationTest {
    @Autowired JdbcTemplate jdbc;
    @Autowired DeviceRepository devices;
    @Autowired StorefrontRepository store;
    @Autowired ReportService reports;
    @Autowired InventoryService inventory;

    @Test void migrationsSeedVietnameseCatalogAndReports() {
        assertThat(jdbc.queryForObject("SELECT COUNT(*) FROM dbo.Roles", Integer.class)).isEqualTo(5);

        assertThat(store.sitemapPaths()).isNotEmpty();
        var results = store.search(new StorefrontSearch("Chuột",null,null,null,null,null,null,"price_asc",0));
        assertThat(results.items()).hasSize(1);
        assertThat(results.total()).isEqualTo(1);
        assertThat(inventory.documents()).isNotEmpty();
        assertThat(inventory.reservations()).isNotNull();
        assertThat(inventory.serialReservations()).isNotNull();
        var range = ReportRange.parse(null, null);
        assertThat(reports.overview(range)).isNotNull();
        assertThat(reports.cashDays(range)).isNotNull();
        assertThat(reports.topProducts(range)).isNotNull();
        assertThat(reports.returns(range)).isNotNull();
        assertThat(reports.repairQueue()).isNotEmpty();
        assertThat(reports.stockByLocation()).isNotEmpty();
        assertThat(reports.expiringWarranties()).isNotNull();
    }

    @Test void roleGrantsMatchTheStockWorkflow() {
        var rows = jdbc.queryForList("""
            SELECT CONCAT(r.RoleCode, ':', p.PermissionCode)
            FROM dbo.RolePermissions rp
            JOIN dbo.Roles r ON rp.RoleID=r.RoleID
            JOIN dbo.Permissions p ON rp.PermissionID=p.PermissionID
            WHERE p.PermissionCode LIKE 'STOCK%'
            """, String.class);
        assertThat(rows).containsExactlyInAnyOrder(
            "OWNER:STOCK_READ", "OWNER:STOCK_RECEIVE", "OWNER:STOCK_ISSUE", "OWNER:STOCK_TRANSFER", "OWNER:STOCK_ADJUST",
            "INVENTORY:STOCK_READ", "INVENTORY:STOCK_RECEIVE", "INVENTORY:STOCK_ISSUE", "INVENTORY:STOCK_TRANSFER", "INVENTORY:STOCK_ADJUST",
            "SALES:STOCK_READ", "TECHNICIAN:STOCK_READ");
    }

    @Test void rowVersionsRejectStaleUpdates() {
        long device = jdbc.queryForObject("SELECT DeviceID FROM dbo.Devices WHERE AssetTag=?", Long.class, "DEMO-D001");
        devices.lock(device);
        byte[] previous = jdbc.queryForObject("SELECT Version FROM dbo.Devices WHERE DeviceID=?", byte[].class, device);
        assertThat(devices.get(device)).isNotNull();
        assertThat(devices.touch(device,previous)).isEqualTo(1);
        assertThat(devices.touch(device,previous)).isZero();
    }

    @Test void usersAndLinkedCustomerAreUnique() {
        long id = jdbc.queryForObject("SELECT UserID FROM dbo.Users WHERE LoginName=?", Long.class, "demo.archived");
        assertThatThrownBy(() -> jdbc.update(
                "INSERT INTO dbo.Users(LoginName,PasswordHash,DisplayName,IsActive) VALUES(?,?,?,0)",
                "DEMO.ARCHIVED","disabled","Thử nghiệm"))
            .isInstanceOf(DataIntegrityViolationException.class);
        String insert = "INSERT INTO dbo.Customers(CustomerCode,FullName,Phone,UserID) VALUES(?,?,?,?)";
        jdbc.update(insert, "CHECK-1","Khách A","TEST",id);
        assertThatThrownBy(() -> jdbc.update(insert,"CHECK-2","Khách B","TEST",id))
            .isInstanceOf(DataIntegrityViolationException.class);
    }
}
