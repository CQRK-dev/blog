package com.blog.listener;

import com.blog.model.User;
import jakarta.servlet.ServletContext;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;

/**
 * 在线人数 & 累计访问量监听器。

 */
public class OnlineCountListener implements HttpSessionListener {

    /** 当前在线人数，用 volatile 保证多线程可见性 */
    private static volatile int onlineCount = 0;

    /**
     * Session 创建时触发（每次有新的访客打开网站）。
     * 这里只累加"累计访问量"，不直接加在线人数——
     * 在线人数要等用户真正登录后才由 userLogin() 去加。
     */
    @Override
    public void sessionCreated(HttpSessionEvent se) {
        HttpSession session = se.getSession();
        ServletContext ctx = session.getServletContext();

        // 确保两个计数器的初始值存在
        if (ctx.getAttribute("onlineCount") == null) {
            ctx.setAttribute("onlineCount", 0);
        }
        if (ctx.getAttribute("totalVisitors") == null) {
            ctx.setAttribute("totalVisitors", 0);
        }

        // 累计访问量 +1（加锁保证原子性）
        synchronized (OnlineCountListener.class) {
            int total = (Integer) ctx.getAttribute("totalVisitors");
            ctx.setAttribute("totalVisitors", total + 1);
        }

        System.out.println("[OnlineCount] Session创建 | 当前在线: " + onlineCount
                + " | 累计访问: " + ctx.getAttribute("totalVisitors"));
    }

    /**
     * Session 销毁时触发（用户退出或 session 超时）。
     * 如果这个 session 里有 loginUser（说明之前登录过），就把在线人数减一。
     */
    @Override
    public void sessionDestroyed(HttpSessionEvent se) {
        HttpSession session = se.getSession();
        ServletContext ctx = session.getServletContext();
        User loginUser = (User) session.getAttribute("loginUser");

        if (loginUser != null) {
            synchronized (OnlineCountListener.class) {
                if (onlineCount > 0) {
                    onlineCount--;
                }
            }
            ctx.setAttribute("onlineCount", onlineCount);
            System.out.println("[OnlineCount] 用户退出: " + loginUser.getUsername()
                    + " | 当前在线: " + onlineCount);
        }
    }

    /**
     * 获取当前在线人数。
     * 前端轮询 /onlineCount 接口时就是这个方法在提供数据。
     */
    public static int getOnlineCount() {
        return onlineCount;
    }

    /**
     * 用户登录成功后调用，在线人数 +1。
     * 由 LoginServlet 在处理登录逻辑时主动调用。
     */
    public static void userLogin(ServletContext ctx) {
        synchronized (OnlineCountListener.class) {
            onlineCount++;
        }
        ctx.setAttribute("onlineCount", onlineCount);
        System.out.println("[OnlineCount] 用户登录成功 | 当前在线: " + onlineCount);
    }

    /**
     * 用户主动点击退出时调用，在线人数 -1。
     * 由 LogoutServlet 在处理退出逻辑时主动调用。
     */
    public static void userLogout(ServletContext ctx) {
        synchronized (OnlineCountListener.class) {
            if (onlineCount > 0) {
                onlineCount--;
            }
        }
        ctx.setAttribute("onlineCount", onlineCount);
        System.out.println("[OnlineCount] 用户主动退出 | 当前在线: " + onlineCount);
    }
}
