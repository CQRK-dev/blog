package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.ArticleImageDao;
import com.blog.dao.CategoryDao;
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
import java.util.List;
import java.util.UUID;

/**
 * 发布文章控制器，负责处理文章的发布和发布页面展示。

 */
@WebServlet("/publish")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 50
)
public class PublishArticleServlet extends HttpServlet {

    /**
     * 处理 GET 请求：展示文章发布页面。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 登录校验：只有登录用户才能进入文章发布页面
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 查询全部分类列表，供发布页面的分类下拉框使用
        CategoryDao categoryDao = new CategoryDao();
        List<Category> categories = categoryDao.listAll();
        request.setAttribute("categories", categories);

        // 转发到文章发布页面
        request.getRequestDispatcher("/publish.jsp").forward(request, response);
    }

    /**
     * 处理 POST 请求：接收并保存用户提交的文章。

     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置请求编码为 UTF-8，确保中文标题和正文正确解析
        request.setCharacterEncoding("UTF-8");

        // 第 1 步：登录校验
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 第 2 步：获取当前登录用户（作为文章的作者）
        User loginUser = (User) session.getAttribute("loginUser");

        // 第 3 步：获取表单数据
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String categoryIdStr = request.getParameter("categoryId");

        // 第 4 步：参数校验 —— 标题和内容是必填项
        if (title == null || title.trim().isEmpty() || content == null || content.trim().isEmpty()) {
            // 标题或内容为空，设置错误提示并返回发布页面
            // 使用 forward 而非 redirect，这样用户已输入的内容不会丢失
            request.setAttribute("error", "标题和内容不能为空");
            forwardToPublish(request, response);
            return;
        }

        // 第 5 步：解析分类 ID（可选参数）
        // 分类不是必选项，如果用户没有选择分类，categoryId 为 null
        Integer categoryId = null;
        if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
            try {
                categoryId = Integer.parseInt(categoryIdStr);
            } catch (NumberFormatException ignored) {
                // 分类 ID 不是合法数字，忽略该参数，文章不归入任何分类
            }
        }

        // 第 6 步：构建文章对象
        // 参数依次为：标题、正文（HTML）、作者 ID、分类 ID
        Article article = new Article(title.trim(), content.trim(), loginUser.getId(), categoryId);

        // 第 7 步：将文章保存到数据库
        ArticleDao articleDao = new ArticleDao();
        int articleId = articleDao.addArticleReturnId(article);

        // 第 8 步：根据入库结果决定后续流程
        if (articleId > 0) {
            // 入库成功（articleId > 0 表示数据库生成了有效的自增 ID）

            // 第 8a 步：处理文章配图上传
            // 构建配图存储目录（优先 webapp，备选项目根目录）
            String webappRoot = getServletContext().getRealPath("/");
            File dir = new File(webappRoot != null ? webappRoot : System.getProperty("user.dir"), "article_images");
            if (!dir.exists()) dir.mkdirs();

            ArticleImageDao imageDao = new ArticleImageDao();
            try {
                // sortOrder 用于给同一篇文章的多张配图排序（sort_order 字段）
                int sortOrder = 0;
                // 遍历 multipart 请求的所有 Part（部件）
                for (Part part : request.getParts()) {
                    // 筛选条件：
                    // 1. Part 名字是 "images"（多文件上传）或 "image"（单文件上传）
                    // 2. Part 大小大于 0（用户确实选择了文件）
                    if ((part.getName().equals("images") || part.getName().equals("image")) && part.getSize() > 0) {
                        // 解析上传文件的原始文件名
                        String fileName = getSubmittedFileName(part);
                        if (fileName != null && !fileName.isEmpty()) {
                            // 提取文件扩展名（如 .jpg, .png）
                            String ext = fileName.substring(fileName.lastIndexOf("."));
                            // 用 UUID 生成唯一文件名，防止同名文件被覆盖
                            String savedName = UUID.randomUUID().toString() + ext;
                            // 将上传的文件写入服务器磁盘
                            part.write(dir.getAbsolutePath() + File.separator + savedName);

                            // 创建文章配图记录并保存到数据库
                            // 路径使用相对路径（article_images/xxx.jpg），方便前端引用
                            ArticleImage image = new ArticleImage(articleId, "article_images/" + savedName, sortOrder++);
                            imageDao.addImage(image);
                        }
                    }
                }
            } catch (Exception e) {
                // 配图处理异常不影响文章本身的发布（文章已经入库成功了），
                // 打印堆栈便于问题排查，但不阻塞正常流程
                e.printStackTrace();
            }

            // 第 8b 步：发布成功，重定向到新文章详情页
            // 用户将看到自己刚刚发布的文章
            response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
        } else {
            // 入库失败（articleId <= 0），可能是数据库异常等原因
            // 设置错误提示并返回发布页面，用户填写的内容通过 forward 保留
            request.setAttribute("error", "发表失败，请稍后重试");
            forwardToPublish(request, response);
        }
    }

    /**
     * 转发回文章发布页面的辅助方法。

     */
    private void forwardToPublish(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 重新查询分类列表，确保发布页面的分类下拉框数据完整
        CategoryDao categoryDao = new CategoryDao();
        List<Category> categories = categoryDao.listAll();
        request.setAttribute("categories", categories);
        // 转发回发布页面，保留用户已输入的标题和内容
        request.getRequestDispatcher("/publish.jsp").forward(request, response);
    }

    /**
     * 从 HTTP 文件上传部件（Part）的 Content-Disposition 请求头中
     * 解析出用户上传文件的原始文件名。

     */
    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("Content-Disposition");
        if (header == null) return null;
        // Content-Disposition 头以分号分隔多个键值对
        for (String token : header.split(";")) {
            token = token.trim();
            // 定位 filename 键值对
            if (token.startsWith("filename")) {
                // 移除 "filename=" 前缀和两端的双引号
                return token.substring(token.indexOf('=') + 2, token.length() - 1);
            }
        }
        return null;
    }
}
