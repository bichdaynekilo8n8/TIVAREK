package com.tivarek.database;

import org.junit.jupiter.api.Test;
import org.springframework.boot.jdbc.autoconfigure.DataSourceProperties;
import org.springframework.mock.env.MockEnvironment;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class MySqlDialectTest {
    @Test void preservesNativeStatementsAndJdbcParameterOrder() {
        String nativeQuery = "SELECT Name FROM Products WHERE Name = ? LIMIT ?, ?";
        assertThat(MySqlDialect.translate(nativeQuery)).isSameAs(nativeQuery);
        String query = "SELECT Name FROM dbo.Products WHERE Name=? ORDER BY Name OFFSET ? ROWS FETCH NEXT ? ROWS ONLY";
        assertThat(MySqlDialect.translate(query)).isEqualTo("SELECT Name FROM Products WHERE Name=? ORDER BY Name LIMIT ?, ?");
    }

    @Test void appliesEachLimitAndKeepsLocksOnTheOuterQuery() {
        String query = "SELECT TOP (25) d.AssetTag,(SELECT TOP 1 i.ImageID FROM dbo.DeviceImages i WHERE i.DeviceID=d.DeviceID ORDER BY i.SortOrder) AS ImageID FROM dbo.Devices d WITH (UPDLOCK,HOLDLOCK) WHERE d.AssetTag=?";
        assertThat(MySqlDialect.translate(query)).isEqualToIgnoringWhitespace(
            "SELECT d.AssetTag,(SELECT i.ImageID FROM DeviceImages i WHERE i.DeviceID=d.DeviceID ORDER BY i.SortOrder LIMIT 1) AS ImageID FROM Devices d WHERE d.AssetTag=? LIMIT 25 FOR UPDATE");
    }

    @Test void separatesDemoAndProductionBeforeConnecting() {
        var properties = new DataSourceProperties();
        var config = new MySqlConfiguration();
        var env = new MockEnvironment();
        env.setActiveProfiles("mysql");
        properties.setUrl("jdbc:mariadb://localhost:3306/shop_live");
        assertThatThrownBy(() -> config.dataSource(properties, env)).isInstanceOf(IllegalStateException.class);
        properties.setUrl("jdbc:mysql://localhost:3306/tivarek_dev?useSSL=true");
        env.setActiveProfiles("mysql-prod");
        assertThatThrownBy(() -> config.dataSource(properties, env)).isInstanceOf(IllegalStateException.class);
        env.setActiveProfiles("mysql", "mysql-prod");
        assertThatThrownBy(() -> config.dataSource(properties, env)).isInstanceOf(IllegalStateException.class);
    }
}
