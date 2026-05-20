package com.blog.controller;

import com.blog.dao.UserDao;
import com.blog.model.User;
import com.blog.listener.OnlineCountListener;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

/**
 * 用户登录控制器（Servlet）。
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    // 日志时间格式
    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss.SSS");

    /**
     * 处理登录 POST 请求（核心方法）。

     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // 设置编码，防止中文乱码
        request.setCharacterEncoding("UTF-8");

        // --- 第1步：获取用户提交的数据 ---
        String username = request.getParameter("username");
        String password = request.getParameter("password");
        String captchaInput = request.getParameter("captcha");

        // 获取客户端信息（写日志用）
        String clientIP = getClientIP(request);
        String userAgent = request.getHeader("User-Agent");
        HttpSession session = request.getSession();
        String sessionId = session.getId();

        // --- 第2步：打印登录请求日志 ---
        logLoginStart(username, clientIP, sessionId, userAgent);

        // --- 第3步：验证码检查 ---
        // 从 Session 里取出 CaptchaServlet 之前生成的验证码原文
        // 注意：验证码存储时是纯字符串，取出时需强转类型
        String sessionCaptcha = (String) session.getAttribute("captcha");

        System.out.println("│ [验证码比对] 用户输入: '" + captchaInput + "' | Session中: '" + sessionCaptcha + "'");

        // 万能验证码：输入 2222 直接通过，方便开发调试，生产环境建议删除
        // 注意：此处使用 "2222".equals(...) 而非 captchaInput.equals("2222") 是为了防止 NPE
        boolean isUniversalPass = "2222".equals(captchaInput != null ? captchaInput.trim() : "");

        // 验证码检查的 5 种分支情况：
        if (isUniversalPass) {
            // 情况 A：万能验证码（开发用后门，生产环境应移除）
            System.out.println("│ [验证码] ★★★ 万能验证码2222，直接放行 ★★★");
            // 万能密码通过后也清理掉Session里的验证码，保持整洁
            session.removeAttribute("captcha");
        } else if (captchaInput == null || captchaInput.trim().isEmpty()) {
            // 情况 B：用户根本没输入验证码
            System.out.println("│ [验证码] 结果: 未填写");
            System.out.println("└──────────────────────────────────────────────────────────");
            request.setAttribute("error", "请输入验证码");
            request.setAttribute("username", username);
            // 不清除Session中的验证码，允许用户重试
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        } else if (sessionCaptcha == null) {
            // 情况 C：Session 中验证码已过期（可能是 Session 超时或用户直接 POST 请求）
            System.out.println("│ [验证码] 结果: Session中验证码已过期");
            System.out.println("└──────────────────────────────────────────────────────────");
            request.setAttribute("error", "验证码已过期，请刷新后重新输入");
            // 回填用户名，方便用户重新输入其他信息
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        } else if (!captchaInput.trim().equalsIgnoreCase(sessionCaptcha.trim())) {
            // 情况 D：验证码输入错误（忽略大小写比较）
            System.out.println("│ [验证码] 结果: 验证码错误！");
            System.out.println("└──────────────────────────────────────────────────────────");
            request.setAttribute("error", "验证码错误，请重新输入");
            request.setAttribute("username", username);
            // 验证码输错了，清除旧的验证码，强制前端刷新验证码图片
            session.removeAttribute("captcha");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        } else {
            // 情况 E：验证码正确，继续后续验证流程
            System.out.println("│ [验证码] 结果: 验证通过 ✓");
            // 验证码正确，清除 Session 中的验证码防止被复用（一次性验证码）
            session.removeAttribute("captcha");
        }

        // --- 第4步：检查用户名是否为空 ---
        if (username == null || username.trim().isEmpty()) {
            System.out.println("│ [用户名] 结果: 未填写");
            System.out.println("└──────────────────────────────────────────────────────────");
            request.setAttribute("error", "请输入用户名");
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        // --- 第5步：检查密码是否为空 ---
        if (password == null || password.trim().isEmpty()) {
            System.out.println("│ [密码] 结果: 未填写");
            System.out.println("└──────────────────────────────────────────────────────────");
            request.setAttribute("error", "请输入密码");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
            return;
        }

        // --- 第6步：查数据库，验证用户身份 ---
        // 使用 try-catch 包裹数据库操作，防止 SQL 异常导致页面 500 错误
        try {
            // 实例化 UserDao，通过用户名在数据库中查找用户记录
            UserDao userDao = new UserDao();
            User user = userDao.findByUsername(username.trim());

            // 6a. 用户不存在
            if (user == null) {
                System.out.println("│ [数据库] 结果: 用户不存在 -> " + username);
                System.out.println("└──────────────────────────────────────────────────────────");
                request.setAttribute("error", "用户不存在");
                request.setAttribute("username", username);
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // 6b. 密码不匹配
            if (!user.getPassword().equals(password.trim())) {
                System.out.println("│ [数据库] 结果: 密码错误 -> 用户名=" + username);
                System.out.println("└──────────────────────────────────────────────────────────");
                request.setAttribute("error", "用户名或密码错误");
                request.setAttribute("username", username);
                request.getRequestDispatcher("/login.jsp").forward(request, response);
                return;
            }

            // --- 第7步：登录成功，写入Session ---
            session.setAttribute("loginUser", user);

            // 通知在线人数监听器，有人登录了
            OnlineCountListener.userLogin(getServletContext());

            // --- 第8步：记住登录账号（存Cookie，方便切换账号） ---
            rememberUser(response, request, user);

            System.out.println("│ [登录结果] ★★★ 登录成功! ★★★");
            System.out.println("│ 用户信息: " + username + " | 角色: " + user.getRole() + " | ID: " + user.getId());
            System.out.println("└──────────────────────────────────────────────────────────");

            // 跳转到首页
            response.sendRedirect(request.getContextPath() + "/index");

        } catch (Exception e) {
            // 数据库异常，打印堆栈并提示用户
            System.err.println("│ [异常] 数据库操作失败: " + e.getMessage());
            e.printStackTrace();
            System.out.println("└──────────────────────────────────────────────────────────");
            request.setAttribute("error", "系统繁忙，请稍后重试");
            request.setAttribute("username", username);
            request.getRequestDispatcher("/login.jsp").forward(request, response);
        }
    }

    /**
     * 处理 GET 请求：直接重定向到登录页面。
     *
     * <p>当用户在地址栏直接访问 {@code /login} 时触发，
     * 无需任何参数，直接跳转到 {@code /login.jsp} 展示登录表单。</p>
     *
     * @param request  HTTP 请求对象
     * @param response HTTP 响应对象
     * @throws ServletException Servlet 异常
     * @throws IOException      I/O 异常
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }

    /**
     * 打印登录请求的结构化起始日志。
     *
     * <p>在验证流程开始前调用，输出包含以下信息的日志框：
     * <ul>
     *   <li>当前时间（精确到毫秒）</li>
     *   <li>用户名（未填写时显示"(未填写)"）</li>
     *   <li>客户端 IP 地址（经 {@link #getClientIP(HttpServletRequest)} 提取）</li>
     *   <li>当前 Session ID</li>
     *   <li>浏览器 User-Agent（超过 100 字符时截断并加"..."）</li>
     * </ul>
     * 日志采用 Unicode 边框字符绘制，在控制台中清晰可读。</p>
     *
     * @param username  用户提交的用户名（可能为 null）
     * @param ip        客户端 IP 地址
     * @param sessionId 当前 Session 的 ID
     * @param userAgent 浏览器 User-Agent 字符串
     */
    private void logLoginStart(String username, String ip, String sessionId, String userAgent) {
        System.out.println("\n╔══════════════════════════════════════════════════════════");
        System.out.println("║ [登录请求] " + LocalDateTime.now().format(FORMATTER));
        System.out.println("╠══════════════════════════════════════════════════════════");
        System.out.println("║ 用户名    : " + (username != null && !username.isEmpty() ? username : "(未填写)"));
        System.out.println("║ 客户端IP  : " + ip);
        System.out.println("║ SessionID : " + sessionId);
        if (userAgent != null) {
            String shortUA = userAgent.length() > 100 ? userAgent.substring(0, 100) + "..." : userAgent;
            System.out.println("║ 浏览器    : " + shortUA);
        }
        System.out.println("╠══════════════════════════════════════════════════════════");
    }

    /**
     * 将登录成功的用户 ID 写入"记住我"Cookie。
     * <p>该 Cookie 用于登录页面的"切换账号"功能，
     * 前端 JS 无法直接读取，但可通过后端读取并展示历史登录账号列表。</p>
     */
    private void rememberUser(HttpServletResponse response, HttpServletRequest request, User user) {
        jakarta.servlet.http.Cookie[] cookies = request.getCookies();
        StringBuilder remembered = new StringBuilder();
        if (cookies != null) {
            for (jakarta.servlet.http.Cookie c : cookies) {
                if ("rememberedUsers".equals(c.getName())) {
                    remembered.append(c.getValue());
                }
            }
        }
        String uid = String.valueOf(user.getId());
        String existing = remembered.toString();
        // 去重：如果Cookie里已经有这个用户ID了就不再重复添加
        if (!existing.contains(uid + ",") && !existing.endsWith(uid) && !existing.equals(uid)) {
            String newValue = existing.isEmpty() ? uid : existing + "," + uid;
            jakarta.servlet.http.Cookie cookie = new jakarta.servlet.http.Cookie("rememberedUsers", newValue);
            cookie.setMaxAge(60 * 60 * 24 * 365); // 一年
            cookie.setPath("/");
            cookie.setHttpOnly(true); // JS读不到这个Cookie，防止XSS攻击
            response.addCookie(cookie);
            System.out.println("│ [Cookie] 已记住用户ID: " + uid);
        }
    }

    /**
     * 从 HTTP 请求中提取客户端的真实 IP 地址。

     * 如果 {@code X-Forwarded-For} 包含多个 IP（逗号分隔），取第一个（最接近客户端的）。</p>
     *
     * @param request HTTP 请求对象
     * @return 客户端真实 IP 地址字符串，不会返回 null
     */
    private String getClientIP(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("X-Real-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("WL-Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        if (ip != null && ip.contains(",")) {
            ip = ip.split(",")[0].trim();
        }
        return ip;
    }
}
