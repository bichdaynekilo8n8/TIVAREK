package com.tivarek.database;

import java.util.regex.Pattern;

/**
 * Compatibility for the finite, application-owned SQL vocabulary from weeks 8–24.
 * Not a general-purpose parser. New MySQL-specific statements omit the dbo prefix.
 * All values (including search terms) remain JDBC parameters in the same order.
 */
final class MySqlDialect {
    private MySqlDialect() {}

    private static final Pattern NESTED_TOP = Pattern.compile(
        "\\(SELECT TOP\\s*\\(?(\\d+)\\)? ([^()]+)\\)", Pattern.CASE_INSENSITIVE);
    private static final Pattern TOP = Pattern.compile(
        "\\bSELECT TOP\\s*\\(?(\\d+)\\)? ", Pattern.CASE_INSENSITIVE);
    private static final Pattern OFFSET = Pattern.compile(
        "OFFSET \\? ROWS FETCH NEXT (\\d+|\\?) ROWS ONLY", Pattern.CASE_INSENSITIVE);
    private static final Pattern LOCAL_MINUTE = Pattern.compile(
        "CONVERT\\(varchar\\(16\\),DATEADD\\(hour,7,([\\w.]+)\\),120\\)", Pattern.CASE_INSENSITIVE);
    private static final Pattern BIGINT = Pattern.compile(
        "CONVERT\\(bigint,([\\w.]+)\\)", Pattern.CASE_INSENSITIVE);
    private static final Pattern LOCK = Pattern.compile(
        "WITH\\s*\\(UPDLOCK,\\s*HOLDLOCK\\)", Pattern.CASE_INSENSITIVE);
    private static final Pattern UNICODE = Pattern.compile("(?<![\\w'])N'");
    private static final Pattern LINES_ALIAS = Pattern.compile("\\blines\\b");

    static String translate(String sql) {
        if (!sql.contains("dbo.")) return sql;

        String q = sql.replace("dbo.", "").replace("[LineNo]", "`LineNo`")
            .replace("COUNT_BIG(", "COUNT(")
            .replace(" AS bigint)", " AS SIGNED)")
            .replace("CAST(NULL AS varchar(24))", "CAST(NULL AS CHAR(24))")
            .replace("CAST(NULL AS nvarchar(600))", "CAST(NULL AS CHAR(600))")
            .replace("'ROLE_' + r.RoleCode", "CONCAT('ROLE_',r.RoleCode)");
        q = LINES_ALIAS.matcher(q).replaceAll("bulkLines");
        q = UNICODE.matcher(q).replaceAll("'");
        q = dates(q);
        // MySQL SUM over integral columns already uses an exact DECIMAL accumulator.
        q = BIGINT.matcher(q).replaceAll("CAST($1 AS SIGNED)");
        q = q.replace("CONVERT(bigint,COALESCE(", "(COALESCE(");
        q = OFFSET.matcher(q).replaceAll("LIMIT ?, $1");
        q = NESTED_TOP.matcher(q).replaceAll("(SELECT $2 LIMIT $1)");
        var top = TOP.matcher(q);
        if (top.find()) {
            String limit = top.group(1);
            q = top.replaceFirst("SELECT ").stripTrailing() + " LIMIT " + limit;
        }
        var lock = LOCK.matcher(q);
        if (lock.find()) q = lock.replaceAll("").stripTrailing() + " FOR UPDATE";
        return q;
    }

    private static String dates(String q) {
        q = LOCAL_MINUTE.matcher(q).replaceAll("DATE_FORMAT(DATE_ADD($1, INTERVAL 7 HOUR),'%Y-%m-%d %H:%i')");
        return q.replace("CONVERT(varchar(10), CAST(DATEADD(hour,7,x.OccurredAt) AS date),23)",
                         "DATE(DATE_ADD(x.OccurredAt, INTERVAL 7 HOUR))")
            .replace("CAST(DATEADD(hour,7,x.OccurredAt) AS date)", "DATE(DATE_ADD(x.OccurredAt, INTERVAL 7 HOUR))")
            .replace("CONVERT(varchar(10),DATEADD(hour,7,EndAt),103)", "DATE_FORMAT(DATE_ADD(EndAt, INTERVAL 7 HOUR),'%d/%m/%Y')")
            .replace("DATEDIFF(day,ReceivedAt,SYSUTCDATETIME())", "DATEDIFF(UTC_TIMESTAMP(3),ReceivedAt)")
            .replace("DATEDIFF(day,SYSUTCDATETIME(),EndAt)", "DATEDIFF(EndAt,UTC_TIMESTAMP(3))")
            .replace("DATEADD(day,30,SYSUTCDATETIME())", "DATE_ADD(UTC_TIMESTAMP(3), INTERVAL 30 DAY)")
            .replace("DATEADD(MINUTE,-10,SYSUTCDATETIME())", "DATE_SUB(UTC_TIMESTAMP(3), INTERVAL 10 MINUTE)")
            .replace("SYSUTCDATETIME()", "UTC_TIMESTAMP(3)");
    }
}
