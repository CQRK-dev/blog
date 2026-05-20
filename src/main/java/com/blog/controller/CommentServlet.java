package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.CommentDao;
import com.blog.dao.CommentImageDao;
import com.blog.model.*;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import jakarta.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.util.UUID;

/**
 * 评论功能控制器，负责处理用户发表评论的请求。
 *
 * <h3>URL 路径</h3>
 * 通过 {@code @WebServlet("/comment")} 注解映射到 {@code /comment} 路径。
 * 只有 POST 请求（提交评论表单）会进入本 Servlet；GET 请求没有处理逻辑。
 *
 * <h3>核心业务流程（doPost 方法）</h3>
 * <ol>
 *   <li><b>登录校验：</b>未登录用户不能发表评论，直接重定向到登录页面。</li>
 *   <li><b>参数校验：</b>检查文章 ID（{@code articleId}）和评论内容（{@code content}）
 *       是否存在且不为空，不合法则跳回首页。</li>
 *   <li><b>保存评论：</b>调用 {@link CommentDao#addCommentReturnId(Comment)}
 *       将评论存入数据库，该方法返回新生成的评论 ID。</li>
 *   <li><b>处理评论配图（可选）：</b>如果用户在评论中上传了图片，遍历
 *       multipart 请求中的所有部件，找到名为 {@code commentImage} 的文件部件，
 *       将图片以 UUID 重命名后保存到服务器的 {@code uploads} 目录下，
 *       并在 {@code comment_images} 表中记录图片路径。</li>
 *   <li><b>更新评论计数：</b>调用 {@link ArticleDao#updateCommentCount(int, int)}
 *       将该文章的评论数 +1。</li>
 *   <li><b>跳转回文章详情页：</b>重定向到 {@code /article?id=文章ID}，
 *       用户即可看到自己刚发表的评论。</li>
 * </ol>
 *
 * <h3>涉及的 DAO 层</h3>
 * <ul>
 *   <li>{@link CommentDao}      — 评论表的增删改查</li>
 *   <li>{@link CommentImageDao} — 评论配图表的增删改查</li>
 *   <li>{@link ArticleDao}      — 文章评论计数更新</li>
 * </ul>
 *
 * <h3>涉及的前端页面</h3>
 * <ul>
 *   <li>未登录 → 重定向到 {@code /login.jsp}</li>
 *   <li>参数不合法 → 重定向到 {@code /index}（首页）</li>
 *   <li>评论成功 → 重定向到 {@code /article?id=文章ID}（文章详情页）</li>
 * </ul>
 *
 * <h3>文件上传配置说明</h3>
 * 本类使用 {@code @MultipartConfig} 注解配置了评论配图上传参数：
 * <ul>
 *   <li>fileSizeThreshold = 1MB  — 内存缓冲阈值</li>
 *   <li>maxFileSize = 10MB       — 单张评论配图最大 10MB</li>
 *   <li>maxRequestSize = 50MB    — 整个请求最大 50MB</li>
 * </ul>
 *
 * @author blog-team
 * @version 1.0
 */
@WebServlet("/comment")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 50
)
public class CommentServlet extends HttpServlet {

    /**
     * 处理 POST 请求：接收并保存用户发表的评论（含可选的评论配图）。
     *
     * <p>这是评论功能的核心方法。用户在某篇文章的详情页填写评论表单并提交后，
     * 表单数据会被发送到这里处理。评论可以包含文字内容和可选的图片附件。</p>
     *
     * <p><b>注意：</b>本方法最终总是通过重定向（sendRedirect）来结束请求，
     * 而不是转发（forward）。这样做的目的是遵循 PRG（Post-Redirect-Get）模式，
     * 避免用户刷新页面时重复提交评论。</p>
     *
     * <h3>请求参数说明</h3>
     * <table border="1">
     *   <tr><th>参数名</th><th>是否必填</th><th>说明</th></tr>
     *   <tr><td>articleId</td><td>是</td>
     *       被评论的文章 ID，评论会关联到这篇文章</td></tr>
     *   <tr><td>content</td><td>是</td>
     *       评论文字内容，trim 后不能为空</td></tr>
     *   <tr><td>commentImage</td><td>否</td>
     *       评论配图文件（从 multipart 请求的 Part 中读取）</td></tr>
     * </table>
     *
     * <h3>调用的外部类</h3>
     * <ul>
     *   <li>{@link CommentDao#addCommentReturnId(Comment)} — 插入评论并返回自增 ID</li>
     *   <li>{@link CommentImageDao#addImage(CommentImage)} — 插入评论配图记录</li>
     *   <li>{@link ArticleDao#updateCommentCount(int, int)} — 更新文章评论计数（+1）</li>
     *   <li>{@link UUID#randomUUID()} — 生成唯一文件名</li>
     * </ul>
     *
     * @param request  HTTP 请求对象，包含评论表单数据和 Session
     * @param response HTTP 响应对象，用于重定向
     * @throws ServletException 处理请求过程中可能抛出的 Servlet 异常
     * @throws IOException      文件保存或重定向过程中可能抛出的 I/O 异常
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置请求编码为 UTF-8，确保中文评论内容正确解析
        request.setCharacterEncoding("UTF-8");

        // 第一关：登录校验
        // 只有登录用户才能发表评论，这是为了防止匿名灌水
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 从 Session 中获取当前登录用户信息
        User loginUser = (User) session.getAttribute("loginUser");

        // 第二关：参数校验
        // 从请求中获取文章 ID 和评论内容
        String articleIdStr = request.getParameter("articleId");
        String content = request.getParameter("content");

        // 如果文章 ID 缺失，或者评论内容为空（null 或纯空白字符），
        // 则无法发表评论，直接跳回首页
        if (articleIdStr == null || content == null || content.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        try {
            // 将文章 ID 从字符串转为整数
            int articleId = Integer.parseInt(articleIdStr);

            // 构建评论对象：关联文章 ID、评论者 ID、评论内容
            Comment comment = new Comment(articleId, loginUser.getId(), content.trim());

            // 实例化数据访问对象
            CommentDao commentDao = new CommentDao();
            ArticleDao articleDao = new ArticleDao();

            // 第三关：保存评论到数据库
            // addCommentReturnId 方法在插入评论后返回数据库自增生成的评论 ID，
            // 后续的配图需要关联到这个评论 ID
            int commentId = commentDao.addCommentReturnId(comment);

            // 只有评论保存成功（commentId > 0）才继续处理配图
            if (commentId > 0) {
                // 第四关：处理评论配图上传（可选功能）
                // 构建上传目录（优先 webapp，备选项目根目录）
                String webappRoot = getServletContext().getRealPath("/");
                File dir = new File(webappRoot != null ? webappRoot : System.getProperty("user.dir"), "uploads");
                // 如果 uploads 目录尚不存在，则创建它
                if (!dir.exists()) dir.mkdirs();

                CommentImageDao commentImageDao = new CommentImageDao();
                try {
                    // sortOrder 用于给同一评论的多张图片排序
                    int sortOrder = 0;
                    // 遍历 multipart 请求中的所有 Part（部件）
                    for (Part part : request.getParts()) {
                        // 筛选条件：
                        // 1. Part 的名字必须是 "commentImage"（对应表单中的 name 属性）
                        // 2. Part 的大小必须大于 0（用户确实选择了文件）
                        if (part.getName().equals("commentImage") && part.getSize() > 0) {
                            // 解析上传文件的原始文件名
                            String fileName = getSubmittedFileName(part);
                            if (fileName != null && !fileName.isEmpty()) {
                                // 提取文件扩展名（如 .jpg, .png）
                                String ext = fileName.substring(fileName.lastIndexOf("."));
                                // 用 UUID 生成唯一文件名，避免多用户上传同名文件导致覆盖
                                String savedName = UUID.randomUUID().toString() + ext;
                                // 将上传的图片写入服务器磁盘
                                part.write(dir.getAbsolutePath() + File.separator + savedName);

                                // 创建评论配图记录对象并保存到数据库
                                // 图片路径使用相对路径，方便前端引用
                                CommentImage image = new CommentImage(commentId, "uploads/" + savedName, sortOrder++);
                                commentImageDao.addImage(image);
                            }
                        }
                    }
                } catch (Exception e) {
                    // 图片处理失败不影响评论本身的保存（评论已经入库成功了），
                    // 打印异常信息用于日志排查，但不要让整个请求崩溃
                    e.printStackTrace();
                }

                // 第五关：更新文章的评论计数 +1
                // 这样文章列表页可以不查评论表就直接显示评论数，提升性能
                articleDao.updateCommentCount(articleId, 1);
            }

            // 评论流程完成，重定向回文章详情页
            // 用户将在页面底部看到自己刚发表的评论
            response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);

        } catch (NumberFormatException e) {
            // articleId 解析失败（不是合法数字），跳回首页
            response.sendRedirect(request.getContextPath() + "/index");
        }
    }

    /**
     * 从 HTTP 文件上传部件（Part）的 Content-Disposition 请求头中
     * 解析出用户上传文件的原始文件名。
     *
     * <p>浏览器上传文件时，Content-Disposition 头会包含如下格式的信息：</p>
     * <pre>
     * Content-Disposition: form-data; name="commentImage"; filename="评论配图.jpg"
     * </pre>
     * 本方法负责从中提取出 {@code filename} 字段的值（即原始文件名）。
     *
     * <p>提取文件名的目的是为了获取文件的扩展名（如 .jpg, .png），
     * 以便在保存文件时保留正确的文件类型标识。</p>
     *
     * @param part HTTP 文件上传部件，包含文件二进制数据和请求头信息
     * @return 原始文件名（如 "评论配图.jpg"），如果头信息中没有文件名则返回 null
     */
    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("Content-Disposition");
        if (header == null) return null;
        // Content-Disposition 头由分号分隔的多个键值对组成
        for (String token : header.split(";")) {
            token = token.trim();
            // 定位到 filename 键值对
            if (token.startsWith("filename")) {
                // 去除 "filename=" 前缀和两端的双引号，得到纯文件名
                return token.substring(token.indexOf('=') + 2, token.length() - 1);
            }
        }
        return null;
    }
}
