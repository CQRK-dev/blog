package com.blog.controller;

import com.blog.listener.OnlineCountListener;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 退出登录控制器，负责处理用户的注销请求。

 */
@WebServlet("/logout")
public class LogoutServlet extends HttpServlet {

    /**
     * 处理退出登录的 GET 请求。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取当前请求关联的会话对象，参数 false 表示不创建新会话
        // 如果用户未登录或会话已过期，则 session 为 null，此时无需做任何清理工作
        HttpSession session = request.getSession(false);
        if (session != null) {
            // 用户确实有有效会话，需要执行退出登录的完整流程：

            // 步骤一：通知在线人数监听器，将当前在线人数计数器减一
            OnlineCountListener.userLogout(getServletContext());

            // 步骤二：销毁当前会话，清除所有存储在 session 中的用户数据
            // 这包括登录用户对象 (loginUser)、用户角色信息等
            session.invalidate();
        }

        // 步骤三：无论之前是否有会话，都重定向到首页
        // getContextPath() 返回应用部署的上下文路径（根路径部署时为空字符串）
        // 使用 sendRedirect 而非 forward 是为了让浏览器地址栏更新为首页 URL
        response.sendRedirect(request.getContextPath() + "/index");
    }
}
