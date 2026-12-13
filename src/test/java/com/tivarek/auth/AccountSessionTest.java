package com.tivarek.auth;

import com.tivarek.TivarekApplication;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.security.core.context.SecurityContext;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.web.context.HttpSessionSecurityContextRepository;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import static org.hamcrest.Matchers.containsString;
import static org.hamcrest.Matchers.not;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestBuilders.formLogin;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.csrf;
import static org.springframework.security.test.web.servlet.response.SecurityMockMvcResultMatchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest(classes = TivarekApplication.class)
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class AccountSessionTest {
    private static final String PASSWORD = "Single-use-sample-42";
    private static final String HASH = new BCryptPasswordEncoder(4).encode(PASSWORD);
    private final String name = "login." + UUID.randomUUID().toString().substring(0, 10);
    @Autowired MockMvc mvc;
    @Autowired JdbcTemplate db;

    private void seed() {
        db.update("INSERT INTO dbo.Users(LoginName,PasswordHash,DisplayName) VALUES (?,?,?)",name,HASH,"Test");
        db.update("""
            INSERT INTO dbo.UserRoles(UserID,RoleID)
            SELECT u.UserID,r.RoleID FROM dbo.Users u CROSS JOIN dbo.Roles r
            WHERE u.LoginName=? AND r.RoleCode='CUSTOMER'
            """,name);
    }

    private MockHttpSession signIn() throws Exception {
        return (MockHttpSession) mvc.perform(formLogin().user(name).password(PASSWORD))
            .andExpect(authenticated().withUsername(name)).andExpect(redirectedUrl("/account"))
            .andReturn().getRequest().getSession(false);
    }

    @Test void mixedCaseSignInPersistsCanonicalNameAndErasesCredentials() throws Exception {
        seed();
        var session = (MockHttpSession) mvc.perform(formLogin().user("  "+name.toUpperCase(java.util.Locale.ROOT)+"  ").password(PASSWORD))
            .andExpect(authenticated().withUsername(name)).andReturn().getRequest().getSession(false);
        var context = (SecurityContext)session.getAttribute(HttpSessionSecurityContextRepository.SPRING_SECURITY_CONTEXT_KEY);
        assertNull(((UserDetails)context.getAuthentication().getPrincipal()).getPassword());
        mvc.perform(get("/api/me").session(session))
            .andExpect(status().isOk()).andExpect(jsonPath("$.username").value(name))
            .andExpect(content().string(not(containsString(HASH))));
    }

    @Test void passwordRotationRevokesOtherBrowserOnNextRequest() throws Exception {
        seed();
        var first = signIn();
        var second = signIn();
        String next = "A-new-password-456";
        mvc.perform(post("/doi-mat-khau").session(first).with(csrf()).param("currentPassword",PASSWORD)
            .param("newPassword",next).param("confirmPassword",next))
            .andExpect(redirectedUrl("/login?passwordChanged"));
        assertTrue(first.isInvalid());
        mvc.perform(get("/api/me").session(second)).andExpect(status().isUnauthorized());
        assertTrue(second.isInvalid());
        mvc.perform(formLogin().user(name).password(next)).andExpect(authenticated().withUsername(name));
    }

    @Test void deactivationRequiresFreshSignIn() throws Exception {
        seed();
        var current = signIn();
        db.update("UPDATE dbo.Users SET IsActive=0 WHERE LoginName=?",name);
        mvc.perform(get("/account").session(current)).andExpect(redirectedUrl("/login?expired"));
        assertTrue(current.isInvalid());
        mvc.perform(formLogin().user(name).password(PASSWORD)).andExpect(unauthenticated());
    }

    @Test void changedAccessRequiresFreshSignIn() throws Exception {
        seed();
        var current = signIn();
        db.update("DELETE FROM dbo.UserRoles WHERE UserID=(SELECT UserID FROM dbo.Users WHERE LoginName=?)",name);
        mvc.perform(get("/api/me").session(current)).andExpect(status().isUnauthorized());
        assertTrue(current.isInvalid());
        mvc.perform(formLogin().user(name).password(PASSWORD)).andExpect(unauthenticated());
    }

    @Test void registrationHonorsUnicodePasswordLimitsAndDoesNotEchoPasswords() throws Exception {
        String tooLong = "ộ".repeat(24)+"9";
        assertFalse(PasswordPolicy.validNewPassword(tooLong));
        assertTrue(PasswordPolicy.validNewPassword("ộ".repeat(23)+"999"));
        assertFalse(PasswordPolicy.validNewPassword("😀😀😀😀😀a1"));
        mvc.perform(post("/register").with(csrf()).param("username",name)
            .param("fullName","Người thử").param("phone","0912345678")
            .param("password",tooLong).param("confirmPassword",tooLong))
            .andExpect(status().isOk()).andExpect(model().attributeExists("failure"))
            .andExpect(content().string(not(containsString(tooLong))));
        assertEquals(0,db.queryForObject("SELECT COUNT(*) FROM dbo.Users WHERE LoginName=?",Integer.class,name));
    }

    @Test void registrationThenSignInAndCustomerProfile() throws Exception {
        mvc.perform(post("/register").with(csrf()).param("username","  "+name+"  ")
            .param("fullName","  Nguyễn Test  ").param("phone","  0912345678  ")
            .param("password",PASSWORD).param("confirmPassword",PASSWORD))
            .andExpect(redirectedUrl("/login?registered"));
        var current = signIn();
        mvc.perform(get("/account").session(current))
            .andExpect(status().isOk()).andExpect(content().string(containsString("Nguyễn Test")));
        mvc.perform(get("/admin").session(current)).andExpect(status().isForbidden());
    }
}
