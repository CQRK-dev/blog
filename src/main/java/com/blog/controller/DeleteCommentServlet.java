package com.blog.controller;

import com.blog.dao.CommentDao;
import com.blog.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 删除评论控制器，负责处理删除指定评论的请求。
 *
 * <h3>URL 路径</h3>
 * 通过 {@code @WebServlet("/deleteComment")} 注解映射到
 * {@code /deleteComment} 路径。仅支持 GET 请求。
 *
 * <h3>核心业务流程（doGet 方法）</h3>
 * <ol>
 *   <li><b>登录校验：</b>未登录用户不能删除任何评论。</li>
 *   <li><b>参数校验：</b>检查请求中是否包含有效的评论 ID（{@code id} 参数）
 *       和文章 ID（{@code articleId} 参数），两者缺一不可。</li>
 *   <li><b>评论存在性校验：</b>通过 {@code id} 查询评论是否存在，
 *       评论不存在则跳回文章详情页。</li>
 *   <li><b>权限校验：</b>只有评论作者本人或管理员可以删除该评论。
 *       其他用户无权删除，这是为了防止恶意删除他人评论。</li>
 *   <li><b>执行删除：</b>调用 {@link CommentDao#deleteComment(int)}
 *       从数据库中删除评论记录。</li>
 *   <li><b>更新评论计数：</b>调用 {@link com.blog.dao.ArticleDao#updateCommentCount(int, int)}
 *       将该文章的评论计数减 1（传入 -1 作为增量）。</li>
 *   <li><b>跳转回文章详情页：</b>重定向到 {@code /article?id=文章ID}，
 *       用户即可看到评论已被删除。</li>
 * </ol>
 *
 * <h3>涉及的 DAO 层</h3>
 * <ul>
 *   <li>{@link CommentDao}  — getCommentById（查评论）、deleteComment（删评论）</li>
 *   <li>{@link com.blog.dao.ArticleDao} — updateCommentCount（更新文章评论计数 -1）</li>
 * </ul>
 *
 * <h3>涉及的前端页面</h3>
 * <ul>
 *   <li>未登录 → 重定向到 {@code /login.jsp}</li>
 *   <li>参数不合法 → 重定向到 {@code /index}（首页）</li>
 *   <li>评论不存在 / 无权限 → 重定向到 {@code /article?id=文章ID}</li>
 *   <li>删除成功 → 重定向到 {@code /article?id=文章ID}</li>
 * </ul>
 *
 * <h3>权限模型</h3>
 * <pre>
 * 可以删除评论的人 = 评论作者本人 OR 网站管理员
 * </pre>
 * 通过比较 {@code comment.getUserId()} 与当前登录用户的 {@code loginUser.getId()}
 * 以及检查 {@code loginUser.isAdmin()} 来实现。
 *
 * <h3>为什么同时需要 id 和 articleId 两个参数？</h3>
 * 因为删除评论后需要跳转回被评论的文章详情页，所以前端在删除链接中
 * 同时传递了评论 ID（用于定位要删除的评论）和文章 ID（用于删除后的跳转目标）：
 * <pre>
 * /deleteComment?id=456&articleId=123
 * </pre>
 *
 * @author blog-team
 * @version 1.0
 */
@WebServlet("/deleteComment")
public class DeleteCommentServlet extends HttpServlet {

    /**
     * 处理 GET 请求：根据评论 ID 删除指定评论。
     *
     * <p>这是删除评论的唯一入口。用户点击文章详情页中某条评论旁边的
     * 「删除」链接时，浏览器以 GET 方式请求本方法。</p>
     *
     * <p><b>为什么只有 GET 没有 POST？</b>删除评论的操作相对简单，
     * 通过链接点击即可完成，不需要提交表单或上传文件。如果未来需要
     * 增加防 CSRF 保护，可以改为 POST + Token 的方式。</p>
     *
     * <h3>请求参数说明</h3>
     * <table border="1">
     *   <tr><th>参数名</th><th>是否必填</th><th>说明</th></tr>
     *   <tr><td>id</td><td>是</td>
     *       要删除的评论 ID（comment 表的主键）</td></tr>
     *   <tr><td>articleId</td><td>是</td>
     *       该评论所属的文章 ID，用于删除后跳转回文章详情页</td></tr>
     * </table>
     *
     * <h3>调用的 DAO 方法</h3>
     * <ul>
     *   <li>{@link CommentDao#getCommentById(int)} — 根据 ID 查询评论，
     *       用于判断评论是否存在以及获取评论的作者信息</li>
     *   <li>{@link CommentDao#deleteComment(int)} — 执行物理删除（直接从数据库删除记录）</li>
     *   <li>{@link com.blog.dao.ArticleDao#updateCommentCount(int, int)} —
     *       更新文章的评论计数，传入 -1 表示评论数减 1</li>
     * </ul>
     *
     * <h3>异常处理</h3>
     * 当 {@code id} 或 {@code articleId} 参数不是合法整数时，
     * 捕获 {@link NumberFormatException} 并重定向到首页。
     *
     * @param request  HTTP 请求对象，携带评论 ID 和文章 ID 参数
     * @param response HTTP 响应对象，用于重定向
     * @throws ServletException 处理过程中可能抛出的 Servlet 异常
     * @throws IOException      重定向过程中可能抛出的 I/O 异常
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 第 1 步：登录校验
        // 未登录用户没有删除权限，直接跳到登录页面
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 第 2 步：获取当前登录用户（后续权限校验需要用到）
        User loginUser = (User) session.getAttribute("loginUser");

        // 第 3 步：获取请求参数
        // id：要删除的评论 ID
        // articleId：文章 ID（用于删除成功后跳回文章页面）
        String commentIdStr = request.getParameter("id");
        String articleIdStr = request.getParameter("articleId");

        // 如果两个参数任一缺失，无法继续处理，跳回首页
        if (commentIdStr == null || articleIdStr == null) {
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        try {
            // 将字符串参数转为整数
            int commentId = Integer.parseInt(commentIdStr);
            int articleId = Integer.parseInt(articleIdStr);

            // 第 4 步：查询评论是否存在
            CommentDao commentDao = new CommentDao();
            Comment comment = commentDao.getCommentById(commentId);

            if (comment == null) {
                // 评论不存在（可能已被其他人删除），跳回文章页
                response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
                return;
            }

            // 第 5 步：权限校验
            // 删除权限判断逻辑：
            // - comment.getUserId() 是评论的作者 ID
            // - loginUser.getId() 是当前登录用户的 ID
            // - loginUser.isAdmin() 判断当前用户是否管理员
            // 两者任一满足即可删除：要么是本人的评论，要么是管理员
            if (comment.getUserId() != loginUser.getId() && !loginUser.isAdmin()) {
                // 不是评论作者也不是管理员，无权删除，跳回文章页
                response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
                return;
            }

            // 第 6 步：权限校验通过，执行物理删除
            commentDao.deleteComment(commentId);

            // 第 7 步：更新文章的评论计数（减 1）
            // 这里使用全限定类名以避免与同包的 CommentDao 类名混淆
            // updateCommentCount(articleId, -1) 中第二个参数 -1 表示增量，
            // SQL 层面会执行 UPDATE articles SET comment_count = comment_count + (-1)
            com.blog.dao.ArticleDao articleDao = new com.blog.dao.ArticleDao();
            articleDao.updateCommentCount(articleId, -1);

            // 第 8 步：重定向回文章详情页，用户即可看到评论已被删除
            response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);

        } catch (NumberFormatException e) {
            // 参数不是合法整数（如 id=abc），跳回首页
            response.sendRedirect(request.getContextPath() + "/index");
        }
    }
}
