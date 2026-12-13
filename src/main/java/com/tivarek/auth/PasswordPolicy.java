package com.tivarek.auth;

import java.nio.charset.StandardCharsets;

public final class PasswordPolicy {
    private PasswordPolicy() {}

    /** BCrypt's upper limit is in bytes, not Java UTF-16 units. Never truncate a password. */
    public static boolean withinLimit(String password) {
        return password != null && password.length() <= 72
            && password.getBytes(StandardCharsets.UTF_8).length <= 72;
    }

    public static boolean validNewPassword(String password) {
        return withinLimit(password) && password.codePointCount(0, password.length()) >= 12
            && password.codePoints().anyMatch(Character::isLetter)
            && password.codePoints().anyMatch(Character::isDigit);
    }
}
