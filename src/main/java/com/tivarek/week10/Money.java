package com.tivarek.week10;

import java.math.BigDecimal;

/** Match the monetary DECIMAL(19,2) columns, including exponent-form inputs. */
public final class Money {
    private Money() { }
    public static boolean valid(BigDecimal value) {
        return value!=null && value.signum()>=0 && value.scale()<=2
            && (long)value.precision()-value.scale()<=17;
    }
}
