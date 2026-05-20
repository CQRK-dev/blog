package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.LikeDao;
import com.blog.model.Article;
import com.blog.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 点赞与取消点赞的控制器，URL 映射为 /like。
 *
 * 核心功能：处理用户对文章的点赞（like）和取消点赞（unlike）操作，

 */
@WebServlet("/like")
public class LikeServlet extends HttpServlet {

    /**
     * 处理 GET 请求：执行点赞或取消点赞操作。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 获取 session 并判断请求是否为 AJAX 调用
        HttpSession session = request.getSession(false);
        boolean isAjax = "true".equals(request.getParameter("ajax"));

        // ===== 第一步：登录校验 =====
        // 未登录用户无法进行点赞/取消点赞操作
        if (session == null || session.getAttribute("loginUser") == null) {
            if (isAjax) {
                // AJAX 请求返回 JSON 错误信息，前端可以弹窗提示用户登录
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"error\":\"请先登录\"}");
            } else {
                // 普通请求重定向到登录页
                response.sendRedirect(request.getContextPath() + "/login.jsp");
            }
            return;
        }

        // 获取当前登录用户（用于点赞记录中的 userId）
        User loginUser = (User) session.getAttribute("loginUser");
        // 获取文章 ID 和操作类型参数
        String articleIdStr = request.getParameter("id");
        String action = request.getParameter("action");

        // ===== 第二步：参数校验 =====
        // 文章 ID 和 action 为必传参数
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
            int articleId = Integer.parseInt(articleIdStr);
            LikeDao likeDao = new LikeDao();
            ArticleDao articleDao = new ArticleDao();

            if ("like".equals(action)) {
                boolean success = likeDao.addLike(loginUser.getId(), articleId);
                if (success) {
                    articleDao.updateLikeCount(articleId, 1);
                }
                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    Article updated = articleDao.findById(articleId);
                    response.getWriter().write("{\"ok\":true,\"liked\":true,\"likeCount\":" + (updated != null ? updated.getLikeCount() : 0) + "}");
                } else {
                    response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
                }
            } else if ("unlike".equals(action)) {
                boolean success = likeDao.removeLike(loginUser.getId(), articleId);
                if (success) {
                    articleDao.updateLikeCount(articleId, -1);
                }
                if (isAjax) {
                    response.setContentType("application/json;charset=UTF-8");
                    Article updated = articleDao.findById(articleId);
                    response.getWriter().write("{\"ok\":true,\"liked\":false,\"likeCount\":" + (updated != null ? updated.getLikeCount() : 0) + "}");
                } else {
                    response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
                }
            }
        } catch (NumberFormatException e) {
            if (isAjax) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"error\":\"参数错误\"}");
            } else {
                response.sendRedirect(request.getContextPath() + "/index");
            }
        } catch (Exception e) {
            e.printStackTrace();
            if (isAjax) {
                response.setContentType("application/json;charset=UTF-8");
                response.getWriter().write("{\"ok\":false,\"error\":\"服务器错误，请稍后重试\"}");
            } else {
                response.sendRedirect(request.getContextPath() + "/index");
            }
        }
    }
}
