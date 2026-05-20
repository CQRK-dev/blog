package com.blog.controller;

import com.blog.dao.UserDao;
import com.blog.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 账号切换控制器，URL 映射为 /switchAccount。

 */
@WebServlet("/switchAccount")
public class SwitchAccountServlet extends HttpServlet {

    /**
     * 处理 POST 请求：根据传入的 userId 参数切换到目标账号。

     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 第一步：登录校验
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 第二步：获取目标用户 ID 参数
        String userIdStr = request.getParameter("userId");
        if (userIdStr == null || userIdStr.trim().isEmpty()) {
            // 没有传入有效的用户 ID，不做任何操作，直接跳回上一页
            redirectBack(request, response);
            return;
        }

        try {
            // 将字符串 ID 转为整数
            int userId = Integer.parseInt(userIdStr.trim());
            UserDao userDao = new UserDao();
            User targetUser = userDao.findById(userId);

            // 第三步：仅在目标用户存在时才执行切换
            if (targetUser != null) {
                // 获取当前登录用户，避免无意义的"自己切换到自己"
                User current = (User) session.getAttribute("loginUser");
                if (current.getId() != userId) {
                    // 核心操作：用目标用户的 User 对象替换 session 中的 loginUser
                    // 此后所有读取 loginUser 的代码拿到的都是目标用户的信息
                    session.setAttribute("loginUser", targetUser);
                }
            }
        } catch (NumberFormatException ignored) {
            // userId 参数不是合法整数，静默忽略
        }

        // 切换完毕，跳回之前的页面
        redirectBack(request, response);
    }

    /**
     * 跳回用户之前浏览的页面，实现"原地切换"的用户体验。

     */
    private void redirectBack(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String referer = request.getHeader("Referer");
        // 只有在 Referer 存在、非空、且不是登录页时才使用 Referer
        if (referer != null && !referer.isEmpty() && !referer.contains("/login.jsp")) {
            response.sendRedirect(referer);
        } else {
            // 兜底：跳转到首页
            response.sendRedirect(request.getContextPath() + "/index");
        }
    }
}
