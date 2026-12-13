package com.tivarek.database;

import com.zaxxer.hikari.HikariDataSource;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.jdbc.autoconfigure.DataSourceProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;

import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.SQLException;
import java.sql.Statement;

/**
 * Single transaction-aware pool. The legacy repository SQL is adapted at the
 * JDBC boundary, before binding values; native MySQL migrations pass through.
 */
@Configuration(proxyBeanMethods = false)
@Profile({"mysql", "mysql-prod"})
class MySqlConfiguration {
    @Bean
    @ConfigurationProperties("spring.datasource.hikari")
    HikariDataSource dataSource(DataSourceProperties properties, Environment env) {
        String url = properties.getUrl();
        if (url == null || !(url.startsWith("jdbc:mariadb://") || url.startsWith("jdbc:mysql://"))) {
            throw new IllegalStateException("TIVAREK_DB_URL phải bắt đầu bằng jdbc:mariadb:// hoặc jdbc:mysql://");
        }
        boolean dev = env.matchesProfiles("mysql");
        if (dev == env.matchesProfiles("mysql-prod") || env.matchesProfiles("dev", "prod", "test")) {
            throw new IllegalStateException("Chỉ chọn một profile database: mysql hoặc mysql-prod.");
        }
        String endpoint = url.split("[?#]", 2)[0];
        String schema = endpoint.substring(endpoint.lastIndexOf('/') + 1);
        if (schema.isBlank() || !endpoint.substring(url.indexOf("//") + 2).contains("/")) {
            throw new IllegalStateException("TIVAREK_DB_URL phải chứa tên database.");
        }
        // Validate before Flyway can create demo records. Never reuse a demo database in production.
        boolean exampleSchema = "tivarek_dev".equals(schema) || schema.endsWith("_test");
        if (dev != exampleSchema) {
            throw new IllegalStateException("mysql cần tivarek_dev hoặc *_test; mysql-prod cần database riêng.");
        }
        var pool = new HikariDataSource() {
            @Override public Connection getConnection() throws SQLException {
                return adapt(Connection.class, super.getConnection());
            }
        };
        pool.setJdbcUrl(url);
        pool.setUsername(properties.getUsername());
        pool.setPassword(properties.getPassword());
        return pool;
    }

    private static <T> T adapt(Class<T> api, T delegate) {
        return api.cast(Proxy.newProxyInstance(api.getClassLoader(), new Class<?>[]{api}, (proxy, method, args) -> {
            String name = method.getName();
            if (method.getDeclaringClass() == Object.class) {
                if ("equals".equals(name)) return proxy == args[0];
                if ("hashCode".equals(name)) return System.identityHashCode(proxy);
            }
            if (args != null && args.length > 0 && args[0] instanceof String sql &&
                    ("prepareStatement".equals(name) || name.startsWith("execute") || "addBatch".equals(name))) {
                args[0] = MySqlDialect.translate(sql);
            }
            try {
                Object result = method.invoke(delegate, args);
                return "createStatement".equals(name) ? adapt(Statement.class, (Statement) result) : result;
            } catch (InvocationTargetException e) {
                // Preserve SQLState/error code for Spring's exception translator.
                throw e.getCause();
            }
        }));
    }
}
