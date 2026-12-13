package com.tivarek.week8;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.HashSet;
import java.util.Set;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

@Service
public class DbUserDetailsService implements UserDetailsService {
    private static final String ACCOUNT_QUERY = """
        SELECT u.UserID, u.LoginName, u.PasswordHash, u.IsActive, r.RoleCode, p.PermissionCode
        FROM dbo.Users u
        LEFT JOIN dbo.UserRoles ur ON ur.UserID=u.UserID
        LEFT JOIN dbo.Roles r ON r.RoleID=ur.RoleID
        LEFT JOIN dbo.RolePermissions rp ON rp.RoleID=r.RoleID
        LEFT JOIN dbo.Permissions p ON p.PermissionID=rp.PermissionID
        WHERE """;
    private final JdbcTemplate jdbc;

    public DbUserDetailsService(JdbcTemplate jdbc) { this.jdbc = jdbc; }

    @Override
    public AccountPrincipal loadUserByUsername(String username) {
        String name = username == null ? "" : username.strip();
        if (name.isBlank() || name.length() > 100) throw invalid();
        // Use the indexed column first, retaining the canonical spelling from the DB.
        // The fallback also supports legacy mixed-case logins on case-sensitive databases.
        var account = find(" u.LoginName=?", name);
        if (account == null) account = find(" LOWER(u.LoginName)=LOWER(?)", name);
        if (account == null) throw invalid();
        return account;
    }

    private AccountPrincipal find(String condition, String name) {
        return jdbc.query(ACCOUNT_QUERY + condition, rs -> {
            if (!rs.next()) return null;
            long id = rs.getLong(1);
            String login = rs.getString(2);
            String hash = rs.getString(3);
            boolean active = rs.getBoolean(4);
            var grants = new HashSet<SimpleGrantedAuthority>();
            do {
                // Never combine permissions of two legacy accounts differing only by case.
                if (rs.getLong(1) != id) throw invalid();
                String role = rs.getString(5);
                String permission = rs.getString(6);
                if (role != null) grants.add(new SimpleGrantedAuthority("ROLE_" + role));
                if (permission != null) grants.add(new SimpleGrantedAuthority(permission));
            } while (rs.next());
            return new AccountPrincipal(id, login, hash, active, grants);
        }, name);
    }

    private static UsernameNotFoundException invalid() {
        return new UsernameNotFoundException("Thông tin đăng nhập không hợp lệ");
    }

    /** Spring erases the BCrypt value after authentication. Keep only a rotation marker. */
    public static final class AccountPrincipal extends User {
        private final long userId;
        private final byte[] passwordMarker;

        private AccountPrincipal(long id, String login, String hash, boolean active,
                                 Set<SimpleGrantedAuthority> grants) {
            super(login, hash, active && !grants.isEmpty(), true, true, true, grants);
            userId = id;
            try {
                passwordMarker = MessageDigest.getInstance("SHA-256")
                    .digest(hash.getBytes(StandardCharsets.UTF_8));
            } catch (NoSuchAlgorithmException e) {
                throw new IllegalStateException(e);
            }
        }

        public boolean matchesCurrent(AccountPrincipal other) {
            return other.isEnabled() && userId == other.userId && getUsername().equals(other.getUsername())
                && getAuthorities().equals(other.getAuthorities())
                && MessageDigest.isEqual(passwordMarker, other.passwordMarker);
        }
    }
}
