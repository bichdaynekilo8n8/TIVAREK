package com.tivarek.week15;

import jakarta.servlet.http.HttpSession;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import java.util.function.Supplier;
import org.springframework.web.util.WebUtils;

/** Cart updates and checkouts must operate on the same snapshot within a session. */
public final class SaleCart {
    private static final String SESSION_KEY = "tivarek.sale.cart.v1";
    private static final String REVISION = SESSION_KEY + ".revision";
    private SaleCart() { }

    static <T> T locked(HttpSession session, Supplier<T> action) {
        synchronized (WebUtils.getSessionMutex(session)) {
            return action.get();
        }
    }

    @SuppressWarnings("unchecked")
    public static Map<String,Integer> get(HttpSession session) {
        return locked(session, () -> {
            Object current=session.getAttribute(SESSION_KEY);
            return current instanceof Map<?,?> ? new LinkedHashMap<>((Map<String,Integer>)current) : new LinkedHashMap<>();
        });
    }

    static String revision(HttpSession session) {
        return locked(session, () -> {
            if (session.getAttribute(REVISION) instanceof String current) return current;
            String revision=UUID.randomUUID().toString();
            session.setAttribute(REVISION, revision);
            return revision;
        });
    }

    public static String key(String kind,long itemId) {
        if(!"BULK".equals(kind) && !"DEVICE".equals(kind)) throw new SaleProblem("Loại mặt hàng không hợp lệ.");
        if(itemId<=0) throw new SaleProblem("Mặt hàng không hợp lệ.");
        return kind+":"+itemId;
    }

    public static void put(HttpSession session,String kind,long id,int qty) {
        if(qty<0 || qty>10000 || ("DEVICE".equals(kind) && qty>1)) throw new SaleProblem("Số lượng không hợp lệ.");
        String key=key(kind,id);
        synchronized (WebUtils.getSessionMutex(session)) {
            var cart=get(session);
            if(qty==0) cart.remove(key);
            else {
                if(!cart.containsKey(key) && cart.size()>=30) throw new SaleProblem("Giỏ hàng tối đa 30 mặt hàng.");
                cart.put(key,qty);
            }
            session.setAttribute(SESSION_KEY,cart);
            session.removeAttribute(REVISION);
        }
    }

    public static void clear(HttpSession session) {
        synchronized (WebUtils.getSessionMutex(session)) {
            session.removeAttribute(SESSION_KEY);
            session.removeAttribute(REVISION);
        }
    }
}
