package com.blog.controller;

import com.blog.dao.FavoriteDao;
import com.blog.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 文章收藏管理的控制器，URL 映射为 /favorite。
 *
 * 核心功能：提供文章的收藏（add）、取消收藏（remove）、收藏列表查看（list）三种操作，
 * 是博客系统中用户"个人化"功能的核心入口。同样支持 AJAX（JSON 响应）和传统页面跳转两种模式。
 *
 * 三种操作模式说明：
 *
 *   1. 收藏列表查看（action=list）：
 *      调用 FavoriteDao.listFavoritesByUser() 查询当前用户收藏的所有文章，
 *      同时通过 ArticleImageDao.getFirstImage() 为每篇文章获取第一张配图（作为封面展示），
 *      最后将数据放入 request 域，转发到 favorites.jsp 页面渲染。
 *
 *   2. 添加收藏（action=add）：
 *      调用 FavoriteDao.addFavorite(userId, articleId) 向收藏表中插入一条记录，
 *      成功后根据 redirect 参数决定跳转目标：
 *        - redirect=favorites → 跳转到收藏列表页
 *        - redirect=profile   → 跳转到个人中心页
 *        - 无 redirect        → 跳转到文章详情页（默认行为）
 *        - 如果是 AJAX 请求   → 返回 JSON {"ok":true,"favorited":true}
 *
 *   3. 取消收藏（action=remove）：
 *      与添加收藏对称，调用 FavoriteDao.removeFavorite() 删除记录，
 *      跳转逻辑与添加收藏完全一致。
 *
 * 多页面跳转支持（redirect 参数）的设计意图：
 *   收藏按钮可能出现在多个页面——文章详情页、文章列表页、甚至用户主页，
 *   通过在请求中携带 redirect 参数，可以让用户在收藏操作后回到原来的页面，
 *   而不是固定跳转到某个页面，提升了用户体验的一致性。
 *
 * 依赖的外部类：
 *   - FavoriteDao.addFavorite(int userId, int articleId)          ：新增收藏记录
 *   - FavoriteDao.removeFavorite(int userId, int articleId)       ：删除收藏记录
 *   - FavoriteDao.listFavoritesByUser(int userId)                 ：查询用户的所有收藏文章
 *   - ArticleImageDao.getFirstImage(int articleId)                ：获取文章第一张配图（用于列表封面展示）
 *
 * @see FavoriteDao 收藏数据访问层
 * @see com.blog.dao.ArticleImageDao 配图数据访问层
 */
@WebServlet("/favorite")
public class FavoriteServlet extends HttpServlet {

    /**
     * 处理 GET 请求：根据 action 参数执行收藏列表、添加收藏或取消收藏操作。
     *
     * 参数：
     *   request  - 包含以下参数：
     *     action   ：操作类型，必传
     *       - "list"   ：查看收藏列表
     *       - "add"    ：添加收藏
     *       - "remove" ：取消收藏
     *     id       ：文章 ID（添加/取消收藏时必传）
     *     ajax     ：可选参数，"true" 表示返回 JSON 格式响应
     *     redirect ：可选参数，指定操作后跳转的目标（"favorites" 或 "profile"）
     *   response - 响应对象
     *
     * 返回值：无
     *   - 收藏列表模式：通过 request dispatcher 转发到 favorites.jsp
     *   - AJAX 模式：输出 JSON 字符串
     *     添加成功：{"ok":true,"favorited":true}
     *     取消成功：{"ok":true,"favorited":false}
     *     失败：    {"ok":false,"error":"错误描述"}
     *   - 普通模式：根据 redirect 参数重定向到不同页面
     *
     * 调用的外部类（按操作类型）：
     *   收藏列表：FavoriteDao.listFavoritesByUser() + ArticleImageDao.getFirstImage()
     *   添加收藏：FavoriteDao.addFavorite()
     *   取消收藏：FavoriteDao.removeFavorite()
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取 session 并判断是否为 AJAX 请求
        HttpSession session = request.getSession(false);
        boolean isAjax = "true".equals(request.getParameter("ajax"));

        // ===== 第一步：登录校验 =====
        // 收藏功能需要登录后才能使用
        if (session == null || session.getAttribute("loginUser") == null) {
            if (isAjax) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"error\":\"请先登录\"}");
            } else {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
            }
            return;
        }

        // 获取当前登录用户
        User loginUser = (User) session.getAttribute("loginUser");
        String action = request.getParameter("action");

        // ========== 操作模式一：查看收藏列表（action="list"） ==========
        // 这个模式比较特殊：不需要文章 ID 参数，查询的是当前用户的所有收藏
        if ("list".equals(action)) {
            // 调用 DAO 层查询用户收藏的所有文章
            FavoriteDao favoriteDao = new FavoriteDao();
            java.util.List<com.blog.model.Article> favs = favoriteDao.listFavoritesByUser(loginUser.getId());

            // 为收藏列表中的每篇文章获取第一张配图作为封面缩略图
            // 这样在收藏列表页中，每篇文章都能显示一张封面图，视觉效果更好
            com.blog.dao.ArticleImageDao imgDao = new com.blog.dao.ArticleImageDao();
            java.util.Map<Integer, String> favImages = new java.util.HashMap<>();
            for (com.blog.model.Article a : favs) {
                // getFirstImage 返回该文章中排序号最小的配图（即第一张上传的图片）
                com.blog.model.ArticleImage first = imgDao.getFirstImage(a.getId());
                if (first != null) favImages.put(a.getId(), first.getImagePath());
            }

            // 将收藏列表和对应的封面图数据放入 request 域
            request.setAttribute("favorites", favs);
            request.setAttribute("articleImages", favImages);
            // 转发到收藏列表 JSP 页面进行渲染
            request.getRequestDispatcher("/favorites.jsp").forward(request, response);
            return;  // 收藏列表操作到此结束，不继续往下执行
        }

        // ========== 操作模式二和三：添加/取消收藏 ==========
        // 这两个操作需要文章 ID 参数
        String articleIdStr = request.getParameter("id");
        if (articleIdStr == null || action == null) {
            if (isAjax) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"error\":\"参数错误\"}");
            } else {
                response.sendRedirect(request.getContextPath() + "/index");
            }
            return;
        }

        try {
            // 将文章 ID 转为整数
            int articleId = Integer.parseInt(articleIdStr);
            FavoriteDao favoriteDao = new FavoriteDao();

            // ===== 操作模式二：添加收藏（action="add"） =====
            if ("add".equals(action)) {
                boolean added = favoriteDao.addFavorite(loginUser.getId(), articleId);
                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"ok\":true,\"favorited\":true}");
                } else {
                    // 普通模式：根据 redirect 参数决定跳转到哪里
                    String redirect = request.getParameter("redirect");
                    if ("favorites".equals(redirect)) {
                        // 用户希望回到收藏列表页
                        response.sendRedirect(request.getContextPath() + "/favorite?action=list");
                    } else if ("profile".equals(redirect)) {
                        // 用户希望回到个人中心页
                        response.sendRedirect(request.getContextPath() + "/profile");
                    } else {
                        // 默认行为：回到文章详情页
                        response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
                    }
                }
            }
            // ===== 操作模式三：取消收藏（action="remove"） =====
            else if ("remove".equals(action)) {
                boolean removed = favoriteDao.removeFavorite(loginUser.getId(), articleId);
                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    response.getWriter().write("{\"ok\":true,\"favorited\":false}");
                } else {
                    // 跳转逻辑与添加收藏完全对称
                    String redirect = request.getParameter("redirect");
                    if ("favorites".equals(redirect)) {
                        response.sendRedirect(request.getContextPath() + "/favorite?action=list");
                    } else if ("profile".equals(redirect)) {
                        response.sendRedirect(request.getContextPath() + "/profile");
                    } else {
                        response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
                    }
                }
            }
        } catch (NumberFormatException e) {
            // 文章 ID 参数格式错误
            if (isAjax) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"error\":\"参数错误\"}");
            } else {
                response.sendRedirect(request.getContextPath() + "/index");
            }
        }
    }
}
