package com.blog.controller;

import com.blog.dao.*;
import com.blog.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 管理后台控制器（Servlet）。

 */
@WebServlet("/admin/*")
public class AdminServlet extends HttpServlet {

    /**
     * 处理 GET 请求：权限校验 + URL 路由分发。
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // --- 第1步：权限检查（两层验证：登录状态 + 管理员角色） ---
        // getSession(false) 不会创建新 Session，如果当前没有 Session 返回 null
        HttpSession session = request.getSession(false);
        // 第一层：检查是否已登录
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        // 从 Session 中取出已登录的用户对象
        User loginUser = (User) session.getAttribute("loginUser");
        // 第二层：检查是否为管理员角色（admin 或 moderator）
        if (!loginUser.isAdmin()) {
            // 不是管理员，踢回首页，不允许访问后台
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        // --- 第2步：解析 URL 路径，根据子路径路由到不同的处理方法 ---
        // getPathInfo() 返回 /admin 后面的部分，如访问 /admin/users → pathInfo = "/users"
        String pathInfo = request.getPathInfo();
        System.out.println("[AdminServlet] 访问路径: " + pathInfo + " | 操作者: " + loginUser.getUsername());

        // 使用 if-else 链进行路由分发（类似前端框架的路由表）
        if (pathInfo == null || pathInfo.equals("/") || pathInfo.equals("/dashboard")) {
            // 匹配 /admin、/admin/、/admin/dashboard → 仪表盘首页
            showDashboard(request, response, loginUser);
        } else if (pathInfo.equals("/users")) {
            // 匹配 /admin/users → 用户管理页面
            showUsers(request, response, loginUser);
        } else if (pathInfo.equals("/articles")) {
            // 匹配 /admin/articles → 文章管理页面
            showArticles(request, response);
        } else if (pathInfo.equals("/categories")) {
            // 匹配 /admin/categories → 分类管理页面
            showCategories(request, response);
        } else if (pathInfo.equals("/comments")) {
            // 匹配 /admin/comments → 评论管理页面
            showComments(request, response);
        } else {
            // 未知路径的兜底处理：直接返回仪表盘首页
            showDashboard(request, response, loginUser);
        }
    }

    /**
     * 处理 POST 请求：接收管理后台的表单提交，执行增/删/改操作。
     *
     * <h3>支持的 POST 操作</h3>

     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // --- 权限检查（与 doGet 逻辑一致） ---
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User loginUser = (User) session.getAttribute("loginUser");
        if (!loginUser.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        // 解析 URL 子路径，确定执行哪个操作
        String pathInfo = request.getPathInfo();
        // 防止表单提交的中文参数乱码
        request.setCharacterEncoding("UTF-8");

        // --- POST 操作 1：切换用户的管理员权限（仅超级管理员可操作） ---
        if (pathInfo.equals("/toggleAdmin")) {
            // 从前端表单获取要操作的用户 ID 和新的权限状态
            String userIdStr = request.getParameter("userId");
            String isAdmin = request.getParameter("isAdmin");
            // 双重保险：参数非空 + 超管权限验证
            if (userIdStr != null && loginUser.isSuperAdmin()) {
                try {
                    int userId = Integer.parseInt(userIdStr);
                    UserDao userDao = new UserDao();
                    // 通过 ID 查询用户记录
                    User user = userDao.findById(userId);
                    // 安全防护：不能修改自己的权限，防止把自己锁在门外无法操作后台
                    if (user != null && userId != loginUser.getId()) {
                        // 反转权限：如果 isAdmin 为 "true" 则取消管理员，否则设为管理员
                        user.setAdmin(!"true".equals(isAdmin));
                        // 更新数据库中的用户记录
                        userDao.updateUser(user);
                        System.out.println("[AdminServlet] 用户权限已更新 | 用户ID: " + userId + " | 操作者: " + loginUser.getUsername());
                    }
                } catch (Exception e) {
                    // 参数格式错误（如 userId 不是数字）时忽略，不做任何操作
                    e.printStackTrace();
                }
            }
            // 操作完成后重定向回用户管理页面
            response.sendRedirect(request.getContextPath() + "/admin/users");
        }
        // --- POST 操作 2：添加或编辑文章分类 ---
        // 有 id 参数 → 编辑已有分类；没有 id 参数 → 新建分类
        else if (pathInfo.equals("/category")) {
            String idStr = request.getParameter("id");
            String name = request.getParameter("name");
            CategoryDao categoryDao = new CategoryDao();
            if (idStr != null && !idStr.isEmpty()) {
                // 有 ID → 编辑已有分类：先查出来，修改名称，再更新回数据库
                try {
                    int id = Integer.parseInt(idStr);
                    Category cat = categoryDao.findById(id);
                    if (cat != null) {
                        cat.setName(name);
                        categoryDao.updateCategory(cat);
                        System.out.println("[AdminServlet] 分类已更新 | ID: " + id + " | 新名称: " + name);
                    }
                } catch (Exception e) {
                    e.printStackTrace();
                }
            } else {
                // 没有 ID → 新建分类：创建新的 Category 对象并插入数据库
                if (name != null && !name.trim().isEmpty()) {
                    Category cat = new Category();
                    cat.setName(name.trim());
                    categoryDao.addCategory(cat);
                    System.out.println("[AdminServlet] 分类已创建 | 名称: " + name);
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/categories");
        }
        // --- POST 操作 3：删除用户（仅超级管理员可操作，且不能删除自己） ---
        else if (pathInfo.equals("/deleteUser")) {
            if (loginUser.isSuperAdmin()) {
                String userIdStr = request.getParameter("id");
                if (userIdStr != null) {
                    try {
                        int userId = Integer.parseInt(userIdStr);
                        if (userId != loginUser.getId()) {
                            new UserDao().deleteUser(userId);
                            System.out.println("[AdminServlet] 用户已删除 | 用户ID: " + userId + " | 操作者: " + loginUser.getUsername());
                        }
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
            response.sendRedirect(request.getContextPath() + "/admin/users");
        }
        // --- 其他请求回仪表盘 ---
        else {
            response.sendRedirect(request.getContextPath() + "/admin");
        }
    }

    /**
     * 显示仪表盘页面。
     * <p>聚合展示后台管理所需的所有核心数据：</p>

     */
    private void showDashboard(HttpServletRequest request, HttpServletResponse response, User loginUser)
            throws ServletException, IOException {
        // 实例化各个 DAO 对象，用于从数据库获取统计数据
        ArticleDao articleDao = new ArticleDao();
        UserDao userDao = new UserDao();
        CommentDao commentDao = new CommentDao();
        CategoryDao categoryDao = new CategoryDao();

        // --- 统计卡片数据：4 个核心 KPI 指标 ---
        request.setAttribute("articleCount", articleDao.countAll());
        request.setAttribute("userCount", userDao.countAll());
        request.setAttribute("commentCount", commentDao.countAll());
        request.setAttribute("categoryCount", categoryDao.countAll());

        // --- 最新文章：只取前 10 篇（按发布时间倒序，最新的排在最前面） ---
        request.setAttribute("recentArticles", articleDao.listRecent(10));

        // --- 全局数据：为管理后台各 Tab 页面预加载的全部数据 ---
        // 前端 admin.jsp 会在不同 Tab 中复用这些数据，减少 HTTP 请求次数
        request.setAttribute("categories", categoryDao.listAllWithArticleCount());
        request.setAttribute("users", userDao.getAllUsers());
        request.setAttribute("allArticles", articleDao.listAll());
        request.setAttribute("allComments", commentDao.getAllWithArticleInfo());

        // 转发到管理后台 JSP 页面进行渲染
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    /**
     * 显示用户管理页面。
     *
     * <p>加载所有用户列表（调用 {@link com.blog.dao.UserDao#getAllUsers()}）
     * 和分类列表（供管理后台导航使用），转发到 {@code /admin.jsp}。</p>

     */
    private void showUsers(HttpServletRequest request, HttpServletResponse response, User loginUser)
            throws ServletException, IOException {
        UserDao userDao = new UserDao();
        request.setAttribute("users", userDao.getAllUsers());
        request.setAttribute("categories", new CategoryDao().listAllWithArticleCount());
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    /**
     * 显示文章管理页面。

     */
    private void showArticles(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ArticleDao articleDao = new ArticleDao();
        request.setAttribute("allArticles", articleDao.listAll());
        request.setAttribute("categories", new CategoryDao().listAllWithArticleCount());
        request.setAttribute("users", new UserDao().getAllUsers());
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    /**
     * 显示分类管理页面。

     */
    private void showCategories(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        CategoryDao categoryDao = new CategoryDao();
        request.setAttribute("categories", categoryDao.listAllWithArticleCount());
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }

    /**
     * 显示评论管理页面。

     */
    private void showComments(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        CommentDao commentDao = new CommentDao();
        request.setAttribute("allComments", commentDao.getAllWithArticleInfo());
        request.setAttribute("categories", new CategoryDao().listAllWithArticleCount());
        request.getRequestDispatcher("/admin.jsp").forward(request, response);
    }
}
