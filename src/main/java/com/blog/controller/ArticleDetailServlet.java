package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.ArticleImageDao;
import com.blog.dao.CategoryDao;
import com.blog.dao.CommentDao;
import com.blog.dao.FavoriteDao;
import com.blog.dao.LikeDao;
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
 * 文章详情页控制器（Servlet）。
 */
@WebServlet("/article")
public class ArticleDetailServlet extends HttpServlet {

    /** 评论每页显示的条数（分页时每页 6 条评论） */
    private static final int COMMENT_PAGE_SIZE = 6;

    /**
     * 处理 GET 请求：加载并展示文章详情页。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // ========== 第 1 步：提取并校验文章 ID 参数 ==========
        String idParam = request.getParameter("id");
        // 如果 URL 中没有传 id 参数或 id 为空字符串，直接跳转到首页
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        // 使用 try-catch 包裹整个业务逻辑，防止文章 ID 格式错误导致 500 错误
        try {
            // 将字符串 ID 转换为整数
            int articleId = Integer.parseInt(idParam);

            // ========== 第 2 步：实例化 DAO 对象 ==========
            // 每个 DAO 负责一张数据库表的操作
            ArticleDao articleDao = new ArticleDao();
            CommentDao commentDao = new CommentDao();
            ArticleImageDao articleImageDao = new ArticleImageDao();
            CategoryDao categoryDao = new CategoryDao();

            // ========== 第 3 步：增加文章阅读量 ==========
            // 每次有人访问文章详情页，阅读量自动 +1（update read_count set read_count = read_count + 1）
            articleDao.incrementReadCount(articleId);

            // ========== 第 4 步：查询文章详情 ==========
            // 按主键 ID 查询完整文章信息（标题、正文、作者、发布时间、分类等）
            Article article = articleDao.findById(articleId);
            // 如果数据库中没有这条记录（可能已被删除），重定向到首页
            if (article == null) {
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // ========== 第 5 步：评论分页加载 ==========
            // 从请求中获取评论页码，默认为第 1 页
            int commentPage = 1;
            String cp = request.getParameter("commentPage");
            if (cp != null && !cp.isEmpty()) {
                try {
                    commentPage = Integer.parseInt(cp);
                    // 防止页码小于 1（如手动修改 URL 为 commentPage=-1）
                    if (commentPage < 1) commentPage = 1;
                }
                catch (NumberFormatException ignored) {
                    // 页码格式错误时忽略，使用默认值 1
                }
            }
            // 计算数据库查询的偏移量：第 2 页 → 跳过前 6 条 → offset = 6
            int commentOffset = (commentPage - 1) * COMMENT_PAGE_SIZE;
            // 分页查询评论列表（LIMIT offset, pageSize）
            List<Comment> comments = commentDao.findByArticlePage(articleId, commentOffset, COMMENT_PAGE_SIZE);
            // 查询该文章的总评论数（用于计算总页数）
            int commentTotal = commentDao.countByArticle(articleId);
            // 构建评论的分页数据对象
            PageBean<Comment> commentPageBean = new PageBean<>(commentPage, COMMENT_PAGE_SIZE, commentTotal, comments);

            // ========== 第 6 步：加载文章配图和分类列表 ==========
            // 获取该文章关联的所有图片（如文章中的插图、封面图等）
            List<ArticleImage> images = articleImageDao.listByArticle(articleId);
            // 获取全部分类列表（供页面导航栏/侧边栏使用）
            List<Category> categories = categoryDao.listAll();

            // ========== 第 7 步：检查当前用户的点赞/收藏状态 ==========
            // 只有已登录用户才需要检查这些交互状态
            HttpSession session = request.getSession(false);
            if (session != null) {
                User loginUser = (User) session.getAttribute("loginUser");
                if (loginUser != null) {
                    // 查询用户是否已点赞该文章（用于按钮高亮/切换状态）
                    LikeDao likeDao = new LikeDao();
                    FavoriteDao favoriteDao = new FavoriteDao();
                    request.setAttribute("isLiked", likeDao.isLiked(loginUser.getId(), articleId));
                    // 查询用户是否已收藏该文章
                    request.setAttribute("isFavorited", favoriteDao.isFavorited(loginUser.getId(), articleId));
                }
            }

            // ========== 第 8 步：将所有数据放入 request，转发给 JSP 渲染 ==========
            request.setAttribute("article", article);                // 文章详情对象
            request.setAttribute("commentPageBean", commentPageBean); // 评论分页数据
            request.setAttribute("images", images);                  // 文章配图列表
            request.setAttribute("categories", categories);          // 分类列表

            // --- 评论分页组件所需的参数 ---
            // 分页链接的基础 URL：/blog/article
            request.setAttribute("_pgBase", request.getContextPath() + "/article");
            // 分页链接的查询参数：id=5&（分页组件会自动拼接 commentPage=N）
            request.setAttribute("_pgQs", "id=" + articleId + "&");
            // 页码按钮列表：[1, 2, 3, ..., 10]
            request.setAttribute("_pgNumbers", commentPageBean.getPageNumbers());

            // 转发到文章详情 JSP 页面，由 JSP 负责 HTML 渲染
            request.getRequestDispatcher("/articleDetail.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            response.sendRedirect(request.getContextPath() + "/index");
        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/index");
        }
    }
}
