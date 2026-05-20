package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.ArticleImageDao;
import com.blog.dao.CommentDao;
import com.blog.dao.CommentImageDao;
import com.blog.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.util.List;

/**
 * 删除文章控制器，负责处理删除指定文章及其关联资源的请求。
 *

 */
@WebServlet("/deleteArticle")
public class DeleteArticleServlet extends HttpServlet {

    /**
     * 处理 GET 方式的删除请求。
     *
  =
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handleDelete(request, response);
    }

    /**
     * 处理 POST 方式的删除请求。
    =
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        handleDelete(request, response);
    }

    /**
     * 文章删除的核心逻辑，doGet 和 doPost 最终都会调用此方法。
    =
     */
    private void handleDelete(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        // 第 1 步：登录校验
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 第 2 步：获取当前登录用户
        User loginUser = (User) session.getAttribute("loginUser");

        // 第 3 步：获取并校验文章 ID 参数
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            // 没有传入文章 ID，无法执行删除，跳回首页
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        try {
            int articleId = Integer.parseInt(idParam);

            // 第 4 步：查询文章是否存在
            ArticleDao articleDao = new ArticleDao();
            Article article = articleDao.findById(articleId);

            if (article == null) {
                // 文章不存在（可能已被删除或 ID 无效），跳回首页
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // 第 5 步：权限校验
            // 只有两种人可以删除文章：
            // 1. 文章作者本人（article.getAuthorId() == loginUser.getId()）
            // 2. 网站管理员（loginUser.isAdmin() == true）
            if (article.getAuthorId() != loginUser.getId() && !loginUser.isAdmin()) {
                // 既不是作者也不是管理员，拒绝删除，跳回首页
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // ===== 权限校验通过，开始执行删除 =====

            // 第 6 步：在删库之前，收集所有需要从磁盘清理的图片路径
            // 为什么要先收集？因为数据库删除（第 7 步）往往伴随着级联删除，
            // 文章被删后，其配图记录（article_images 表）和评论配图记录
            // （comment_images 表）也会一起被删，届时无法再查询到图片路径。

            // 6a. 收集文章配图的路径
            ArticleImageDao articleImageDao = new ArticleImageDao();
            List<ArticleImage> articleImages = articleImageDao.listByArticle(articleId);

            // 6b. 收集评论配图的路径
            // 先查出该文章下的所有评论，再逐一查出每条评论的配图
            CommentDao commentDao = new CommentDao();
            CommentImageDao commentImageDao = new CommentImageDao();
            List<Comment> comments = commentDao.listByArticle(articleId);
            java.util.List<String> commentImagePaths = new java.util.ArrayList<>();
            // 嵌套循环：遍历每篇文章的每条评论的每张配图
            for (Comment c : comments) {
                List<CommentImage> cimgs = commentImageDao.listByComment(c.getId());
                for (CommentImage ci : cimgs) {
                    // 将配图路径存入待清理列表
                    commentImagePaths.add(ci.getImagePath());
                }
            }

            // 第 7 步：从数据库删除文章记录
            // 此操作通常会级联删除该文章的评论、点赞、收藏、配图等关联数据
            articleDao.deleteArticle(articleId);

            // 第 8 步：清理服务器磁盘上的图片文件
            String webappRoot = getServletContext().getRealPath("/");
            File baseDir = new File(webappRoot != null ? webappRoot : System.getProperty("user.dir"));

            // 8a. 删除文章配图文件
            for (ArticleImage ai : articleImages) {
                File f = new File(baseDir, ai.getImagePath());
                if (f.exists()) f.delete();
            }

            // 8b. 删除评论配图文件
            for (String path : commentImagePaths) {
                File f = new File(baseDir, path);
                if (f.exists()) f.delete();
            }

            // 打印删除日志：记录删除了多少张图片，方便运维排查
            // 注意：这是日志打印语句，不要修改
            System.out.println("[DeleteArticle] 文章 " + articleId + " 已删除，清理了 "
                + articleImages.size() + " 张文章图片和 " + commentImagePaths.size() + " 张评论图片");

        } catch (NumberFormatException e) {
            // 文章 ID 不是合法数字（比如被手动篡改为 "abc"），
            // 静默处理，不做错误提示，跳回首页
            // ignore
        }
        // 无论成功还是失败，最终都跳转回首页
        response.sendRedirect(request.getContextPath() + "/index");
    }
}
