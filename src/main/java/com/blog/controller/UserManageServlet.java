package com.blog.controller;

import com.blog.dao.*;
import com.blog.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * 用户管理后台控制器，提供管理员对用户和文章的增删改查管理功能。

 */
@WebServlet("/admin/users")
public class UserManageServlet extends HttpServlet {

    /**
     * 处理管理后台的 GET 请求：鉴权 -> 执行操作 -> 加载数据 -> 转发到页面。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // ==================== 第一步：访问控制 ====================

        // 获取当前会话（不创建新会话），检查用户是否已登录
        HttpSession session = request.getSession(false);

        // 会话不存在 或 会话中没有登录用户属性 → 用户未登录
        if (session == null || session.getAttribute("loginUser") == null) {
            // 重定向到登录页面，让用户先登录
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return; // 提前返回，不再继续后续处理
        }

        // 从会话中取出登录用户对象，用于后续的权限判断
        User loginUser = (User) session.getAttribute("loginUser");

        // 已登录但不是管理员 → 权限不足，不能访问管理后台
        if (!loginUser.isAdmin()) {
            // 重定向到首页，相当于"请回吧，这里不让你进"
            response.sendRedirect(request.getContextPath() + "/index");
            return; // 提前返回
        }

        // ==================== 第二步：解析并执行管理操作 ====================

        // 获取 action 参数，决定要执行哪种管理操作
        String action = request.getParameter("action");

        // ── 操作分支一：删除用户（仅超级管理员可用） ──
        // 双重条件：action 值匹配 AND 当前用户是超级管理员
        if ("deleteUser".equals(action) && loginUser.isSuperAdmin()) {
            String uid = request.getParameter("uid");
            if (uid != null) {
                try {
                    int userId = Integer.parseInt(uid);
                    // 安全检查：不能删除自己，否则超级管理员会把自己的账号删掉
                    if (userId != loginUser.getId()) {
                        // 调用 DAO 层执行数据库删除操作
                        new UserDao().deleteUser(userId);
                    }
                    // 如果 userId 等于当前用户 ID，静默忽略，不做任何操作
                } catch (NumberFormatException ignored) {
                    // URL 参数中的 uid 不是合法整数（可能被恶意篡改），静默忽略
                }
            }
        }
        // ── 操作分支二：删除文章（管理员通用权限） ──
        else if ("deleteArticle".equals(action)) {
            String aid = request.getParameter("aid");
            if (aid != null) {
                try {
                    // 调用 ArticleDao 执行删除，管理员可以删除任意文章
                    new ArticleDao().deleteArticle(Integer.parseInt(aid));
                } catch (NumberFormatException ignored) {
                    // aid 参数格式非法，静默忽略
                }
            }
        }
        // ── 操作分支三：修改用户角色（仅超级管理员可用） ──
        else if ("setRole".equals(action) && loginUser.isSuperAdmin()) {
            String uid = request.getParameter("uid");
            String role = request.getParameter("role");
            // 两个参数都必须存在，缺少任何一个都无法执行
            if (uid != null && role != null) {
                try {
                    UserDao userDao = new UserDao();
                    // 先查出目标用户的完整信息
                    User target = userDao.findById(Integer.parseInt(uid));
                    // 安全检查：目标用户必须存在，且不能修改自己的角色
                    // 修改自己的角色是危险的——如果把自己降级为普通用户，就再也进不了管理后台了
                    if (target != null && target.getId() != loginUser.getId()) {
                        // 修改角色并写回数据库
                        target.setRole(role);
                        userDao.updateUser(target);
                    }
                } catch (NumberFormatException ignored) {
                    // uid 参数格式非法，静默忽略
                }
            }
        }
        // 注意：如果 action 参数为 null 或不是以上三种操作，
        // 则不执行任何管理操作，直接进入第三步——加载数据渲染页面

        // ==================== 第三步：加载数据，准备渲染管理后台页面 ====================

        // 创建 DAO 实例，用于从数据库加载数据
        UserDao userDao = new UserDao();
        ArticleDao articleDao = new ArticleDao();

        // 获取系统中的所有注册用户列表（用于用户管理表格）
        List<User> users = userDao.getAllUsers();

        // 获取所有文章列表（用于文章管理表格，方便管理员审核/删除违规内容）
        List<Article> allArticles = articleDao.listAll();

        // 将数据设置为 request 属性，JSP 页面可以通过这些属性获取数据
        request.setAttribute("users", users);               // 用户列表
        request.setAttribute("allArticles", allArticles);   // 文章列表
        request.setAttribute("articleDao", articleDao);     // 文章 DAO 实例（JSP 中可能用于获取文章作者等信息）

        // 服务端转发到管理后台 JSP 页面
        // 使用 forward（转发）而非 redirect（重定向）：
        // - 转发后地址栏仍然是 /admin/users，不会暴露 JSP 文件路径
        // - request 属性中的 users 和 allArticles 数据可以直接在 admin.jsp 中使用，不会丢失
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }
}
