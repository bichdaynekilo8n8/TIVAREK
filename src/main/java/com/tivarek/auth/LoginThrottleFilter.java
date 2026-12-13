package com.tivarek.auth;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import org.springframework.http.HttpMethod;
import org.springframework.security.web.servlet.util.matcher.PathPatternRequestMatcher;
import org.springframework.security.web.util.matcher.RequestMatcher;
import org.springframework.web.filter.OncePerRequestFilter;

/** Applied only inside Spring Security's filter chain, before form login. */
public final class LoginThrottleFilter extends OncePerRequestFilter {
    private static final RequestMatcher LOGIN = PathPatternRequestMatcher.withDefaults()
        .matcher(HttpMethod.POST, "/login");
    private final LoginAttemptGuard attempts;

    public LoginThrottleFilter(LoginAttemptGuard attempts) { this.attempts = attempts; }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response,
                                    FilterChain chain) throws ServletException, IOException {
        if (LOGIN.matches(request)) {
            long seconds = attempts.retryAfterSeconds(request.getParameter("username"), request.getRemoteAddr());
            if (seconds > 0) {
                response.setStatus(429);
                response.setHeader("Retry-After", Long.toString(seconds));
                response.setHeader("Cache-Control", "no-store");
                response.setContentType("text/plain;charset=UTF-8");
                response.getWriter().write("Bạn đã thử đăng nhập quá nhiều lần. Vui lòng quay lại trang đăng nhập và thử lại sau "
                    + seconds + " giây.");
                return;
            }
        }
        chain.doFilter(request, response);
    }
}
