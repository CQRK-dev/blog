package com.blog.controller;

import com.blog.listener.OnlineCountListener;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 在线人数统计查询接口，以 JSON 格式向前端实时返回网站的在线统计数据。

 */
@WebServlet("/onlineCount")
public class OnlineCountServlet extends HttpServlet {

    /**
     * 处理前端发起的在线人数查询请求，返回 JSON 格式的统计数据。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置响应内容的 MIME 类型为 JSON，并指定字符编码为 UTF-8
        // 这样做能确保中文字符不会被乱码，前端可以正确解析
        response.setContentType("application/json;charset=UTF-8");

        // 设置 HTTP 响应头，禁止浏览器缓存本次请求的结果
        // no-cache 表示浏览器可以缓存，但每次使用前必须向服务器验证
        // 这对于实时性要求高的在线统计数据至关重要
        response.setHeader("Cache-Control", "no-cache");

        // 从 OnlineCountListener 获取当前在线的用户数量
        // 该值是实时的，由 HttpSessionListener 的 sessionCreated 和 sessionDestroyed 事件维护
        int onlineCount = OnlineCountListener.getOnlineCount();

        // 从 ServletContext（应用级全局作用域）中读取累计访问量属性
        // 该属性在 OnlineCountListener.contextInitialized 中初始化
        // 每次新会话创建时（即新访客到达），OnlineCountListener 会将其自增
        Integer totalVisitors = (Integer) getServletContext().getAttribute("totalVisitors");

        // 防御性检查：如果累计访问量属性尚未初始化（理论上不会发生，但做安全兜底）
        if (totalVisitors == null) {
            totalVisitors = 0;
        }

        // 使用 String.format 将两个整数值拼接到 JSON 模板中
        // 手动拼接 JSON 是为了避免引入第三方库（如 Gson/Jackson）增加依赖
        // %d 是整数格式化占位符，分别对应 onlineCount 和 totalVisitors
        String json = String.format(
                "{\"onlineCount\":%d,\"totalVisitors\":%d}",
                onlineCount, totalVisitors);

        // 将拼接好的 JSON 字符串写入 HTTP 响应体，发送给前端
        response.getWriter().write(json);
    }
}
