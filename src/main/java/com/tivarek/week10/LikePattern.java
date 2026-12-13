package com.tivarek.week10;

/** Literal substring for prepared statements using LIKE ? ESCAPE '~'. */
public final class LikePattern {
    private LikePattern() { }
    public static String contains(String text) {
        return "%" + text.replace("~","~~").replace("%","~%").replace("_","~_").replace("[","~[") + "%";
    }
}
