package com.blog.filter;

import com.blog.model.User;
import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Arrays;
import java.util.List;

/*
 * 登录拦截过滤器
 * 干啥的：在每次请求到达后端之前，先检查用户是否登录
 * 如果访问的是公开页面（如首页、登录页等），直接放行
 * 如果访问的是需要登录的页面但用户没登录，就重定向到登录页

 */
@WebFilter(urlPatterns = "/*", filterName = "loginFilter", dispatcherTypes = {DispatcherType.REQUEST, DispatcherType.FORWARD})
public class LoginFilter implements Filter {

    // 日志用的时间格式
    private static final DateTimeFormatter FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    /*
     * 公开路径白名单

     */
    private static final List<String> PUBLIC_PATHS = Arrays.asList(
        "/login", "/login.jsp",       // 登录相关
        "/register", "/register.jsp", // 注册相关
        "/captcha",                   // 验证码图片接口（必须放行！）
        "/index", "/index.jsp",       // 首页
        "/article",                   // 文章详情
        "/showImage",                 // 图片展示
        "/success.jsp",               // 操作成功页
        "/profile",                   // 个人主页（后续单独做权限控制）
        "/admin", "/admin/",          // 管理后台（内部会再做管理员权限校验）
        "/favorite",                  // 收藏（内部会校验登录）
        "/like",                      // 点赞（内部会校验登录）
        "/publish",                   // 发布页（内部会校验登录）
        "/onlineCount",               // 在线人数接口
        "/css/", "/js/", "/images/",  // 静态资源目录
        "/头像/", "/article_images/", "/uploads/"  // 文件上传目录
    );

    /*
     * 过滤器初始化
     * 服务器启动时调用一次，打印配置信息方便排查
     */
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        System.out.println("\n╔══════════════════════════════════════════════════════════");
        System.out.println("║ [LoginFilter] 登录过滤器启动");
        System.out.println("╠══════════════════════════════════════════════════════════");
        System.out.println("║ 公开路径（无需登录）:");
        for (String path : PUBLIC_PATHS) {
            System.out.println("║   -> " + path);
        }
        System.out.println("║ 静态资源后缀自动放行: .css .js .jpg .png .gif .bmp .ico .svg .woff .ttf");
        System.out.println("╚══════════════════════════════════════════════════════════");
    }

    /*
     * 每个请求都会经过这个方法
     * 这是过滤器的核心逻辑
     */
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        // 把通用的ServletRequest转成Http专用的，这样才能获取HTTP相关信息
        HttpServletRequest httpRequest = (HttpServletRequest) request;
        HttpServletResponse httpResponse = (HttpServletResponse) response;

        // --- 解析请求信息 ---
        String contextPath = httpRequest.getContextPath();
        String requestURI = httpRequest.getRequestURI();
        String relativePath = requestURI.substring(contextPath.length());
        String method = httpRequest.getMethod();
        String queryString = httpRequest.getQueryString();
        String clientIP = getClientIP(httpRequest);
        String userAgent = httpRequest.getHeader("User-Agent");
        String referer = httpRequest.getHeader("Referer");

        // Session信息
        HttpSession session = httpRequest.getSession(false);
        String sessionId = session != null ? session.getId() : "无Session";

        // --- 打印请求日志（每个请求都打，方便追踪） ---
        logRequest(method, relativePath, queryString, clientIP, userAgent, referer, sessionId);

        // --- 第1步：检查是不是公开路径 ---
        if (isPublicPath(relativePath)) {
            // 如果是验证码请求，额外打印一行醒目提示
            if (relativePath.startsWith("/captcha")) {
                log("[验证码] 验证码图片请求放行 | IP: " + clientIP + " | Session: " + sessionId);
            } else {
                log("[公开路径] 放行: " + relativePath);
            }
            chain.doFilter(request, response);
            return;
        }

        // --- 第2步：检查是不是静态资源 ---
        String lower = relativePath.toLowerCase();
        if (lower.endsWith(".css") || lower.endsWith(".js")
                || lower.endsWith(".jpg") || lower.endsWith(".jpeg")
                || lower.endsWith(".png") || lower.endsWith(".gif")
                || lower.endsWith(".bmp") || lower.endsWith(".ico")
                || lower.endsWith(".svg") || lower.endsWith(".woff")
                || lower.endsWith(".woff2") || lower.endsWith(".ttf")) {
            log("[静态资源] 放行: " + relativePath);
            chain.doFilter(request, response);
            return;
        }

        // --- 第3步：需要登录验证 ---
        // 情况A：连Session都没有，肯定是没登录
        if (session == null) {
            log("[拦截] Session不存在 | 路径: " + relativePath + " | IP: " + clientIP);
            httpResponse.sendRedirect(contextPath + "/login.jsp");
            return;
        }

        // 情况B：有Session但里面没有用户信息，也是没登录
        User loginUser = (User) session.getAttribute("loginUser");
        if (loginUser == null) {
            log("[拦截] 用户未登录 | SessionID: " + sessionId + " | 路径: " + relativePath + " | IP: " + clientIP);
            httpResponse.sendRedirect(contextPath + "/login.jsp");
            return;
        }

        // 情况C：已登录，放行
        log("[放行] 已登录用户 | 用户: " + loginUser.getUsername()
            + " | 角色: " + loginUser.getRole()
            + " | SessionID: " + sessionId
            + " | 路径: " + relativePath);

        // 把请求继续传给下一个过滤器或目标Servlet
        chain.doFilter(request, response);
    }

    /*
     * 打印请求的详细信息
     * 格式化为框框样式，在控制台里更好看
     */
    private void logRequest(String method, String path, String query, String ip,
                            String userAgent, String referer, String sessionId) {
        StringBuilder sb = new StringBuilder();
        sb.append("\n┌─────────────────────────────────────────────────────────────");
        sb.append("\n│ [请求] ").append(LocalDateTime.now().format(FORMATTER));
        sb.append("\n├─ 方法: ").append(method);
        sb.append("\n├─ 路径: ").append(path);
        if (query != null && !query.isEmpty()) {
            sb.append("?").append(query);
        }
        sb.append("\n├─ 客户端IP: ").append(ip);
        sb.append("\n├─ SessionID: ").append(sessionId);
        if (referer != null && !referer.isEmpty()) {
            // 来源地址太长就截断
            String shortRef = referer.length() > 80 ? referer.substring(0, 80) + "..." : referer;
            sb.append("\n├─ 来源: ").append(shortRef);
        }
        sb.append("\n└─────────────────────────────────────────────────────────────");
        System.out.println(sb.toString());
    }

    /*
     * 获取客户端真实IP
     * 先尝试从各个代理头里取，取不到再用最原始的RemoteAddr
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
            ip = request.getHeader("HTTP_CLIENT_IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("HTTP_X_FORWARDED_FOR");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        // 多级代理时，取第一个（离用户最近的）
        if (ip != null && ip.contains(",")) {
            ip = ip.split(",")[0].trim();
        }
        return ip;
    }

    /*
     * 判断请求路径是否在白名单里
     * 支持精确匹配和前匹配（/admin 能匹配 /admin/xxx）
     */
    private boolean isPublicPath(String path) {
        // 去掉查询参数，因为白名单比对不需要参数
        String pathOnly = path.contains("?") ? path.substring(0, path.indexOf('?')) : path;
        for (String p : PUBLIC_PATHS) {
            if (pathOnly.startsWith(p) || pathOnly.equals(p)) {
                return true;
            }
        }
        return false;
    }

    /*
     * 统一的日志输出方法
     * 带时间戳和过滤器标识，方便在海量日志中搜索
     */
    private void log(String message) {
        System.out.println("[" + LocalDateTime.now().format(FORMATTER) + "] [LoginFilter] " + message);
    }

    /*
     * 过滤器销毁
     * 服务器关闭时调用
     */
    @Override
    public void destroy() {
        System.out.println("\n╔══════════════════════════════════════════════════════════");
        System.out.println("║ [LoginFilter] 登录过滤器已销毁");
        System.out.println("╚══════════════════════════════════════════════════════════");
    }
}
