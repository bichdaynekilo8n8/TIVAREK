package com.tivarek.auth;

import com.tivarek.week8.DbUserDetailsService.AccountPrincipal;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.dao.DataAccessException;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.security.web.authentication.logout.SecurityContextLogoutHandler;
import org.springframework.web.filter.OncePerRequestFilter;

/** Recheck a signed-in account before dispatch, including customer/cart pages with optional login. */
public final class AccountSessionFilter extends OncePerRequestFilter {
    private final UserDetailsService users;
    private final SecurityContextLogoutHandler logout = new SecurityContextLogoutHandler();

    public AccountSessionFilter(UserDetailsService users) { this.users = users; }

    @Override
    protected boolean shouldNotFilter(HttpServletRequest request) {
        String path = request.getRequestURI().substring(request.getContextPath().length());
        return path.startsWith("/css/") || path.startsWith("/js/") || path.startsWith("/images/")
            || path.equals("/favicon.ico") || path.equals("/actuator/health");
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        var auth = SecurityContextHolder.getContext().getAuthentication();
        if (auth != null && auth.isAuthenticated() && auth.getPrincipal() instanceof AccountPrincipal signedIn) {
            boolean valid;
            try {
                valid = users.loadUserByUsername(signedIn.getUsername()) instanceof AccountPrincipal current
                    && signedIn.matchesCurrent(current);
            } catch (UsernameNotFoundException missing) {
                valid = false;
            } catch (DataAccessException unavailable) {
                // Temporary DB outage: don't trust cached permissions, but allow a later retry.
                response.setStatus(HttpServletResponse.SC_SERVICE_UNAVAILABLE);
                response.setHeader("Retry-After", "30");
                response.setContentType("text/plain;charset=UTF-8");
                response.getWriter().write("Chưa thể xác nhận tài khoản. Vui lòng thử lại sau.");
                return;
            }
            if (!valid) {
                logout.logout(request, response, auth);
                String context = request.getContextPath();
                if (request.getRequestURI().startsWith(context + "/api/"))
                    response.setStatus(HttpServletResponse.SC_UNAUTHORIZED);
                else response.sendRedirect(context + "/login?expired");
                return;
            }
        }
        chain.doFilter(request, response);
    }
}
