package com.tivarek.auth;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.authority.AuthorityUtils;

/** Only server-owned local destinations, including accounts with custom permissions. */
public final class AccountLanding {
    private AccountLanding() {}

    public static String path(Authentication auth) {
        var grants = AuthorityUtils.authorityListToSet(auth.getAuthorities());
        if (grants.contains("ADMIN_ACCESS")) return "/admin";
        if (grants.contains("CUSTOMER_SELF_READ")) return "/account";
        return "/";
    }
}
