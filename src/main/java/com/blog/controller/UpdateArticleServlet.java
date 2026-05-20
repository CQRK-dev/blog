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
 * 更新文章的控制器，URL 映射为 /updateArticle。
 *
 * 核心功能：提供文章的编辑和保存能力，是博客系统中文章管理模块的关键入口。
 * 同时支持 GET 和 POST 两种请求方式，分别对应"进入编辑页面"和"提交修改"两个阶段。
 *
 * GET 请求流程：
 *   1. 校验登录状态——未登录用户重定向到登录页
 *   2. 获取文章 ID 参数，调用 ArticleDao.findById() 查询文章信息
 *   3. 权限校验——只有「文章原作者」或「管理员」才能进入编辑页
 *   4. 调用 CategoryDao.listAll() 获取全部分类列表（供下拉框使用）
 *   5. 调用 ArticleImageDao.listByArticle() 获取该文章已有的配图列表
 *   6. 将文章、分类、配图三个数据放入 request 域，转发到 updateArticle.jsp 页面
 *
 * POST 请求流程：
 *   支持两种操作，通过 action 参数区分：
 *   - action=deleteImage：删除某张已有配图（AJAX 风格接口），删完后重定向回编辑页
 *   - 默认（无 action 参数）：保存修改——更新标题、正文、分类，同时处理新上传的配图文件
 *   两种操作都会做登录校验和权限校验。
 *
 * 依赖的外部类：
 *   - ArticleDao：文章增删改查
 *   - ArticleImageDao：文章配图管理（查询、新增、删除）
 *   - CategoryDao：分类管理
 *   - Article、User、Category、ArticleImage：数据模型
 *
 * 文件上传配置（@MultipartConfig）：
 *   - fileSizeThreshold：1MB 以下文件存储在内存中，超过则写入临时磁盘
 *   - maxFileSize：单文件最大 10MB
 *   - maxRequestSize：整个请求最大 50MB
 *
 * @see ArticleDao 文章数据访问层
 * @see ArticleImageDao 配图数据访问层
 * @see CategoryDao 分类数据访问层
 */
@WebServlet("/updateArticle")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,       // 1MB：小于此值的文件保存在内存中，避免频繁磁盘IO
    maxFileSize = 1024 * 1024 * 10,        // 10MB：单张图片大小上限
    maxRequestSize = 1024 * 1024 * 50      // 50MB：整个 multipart 请求体上限（含多张图片+文本字段）
)
public class UpdateArticleServlet extends HttpServlet {

    /**
     * 处理 GET 请求：加载文章当前数据，展示编辑页面（updateArticle.jsp）。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 第一步：校验登录状态，未登录用户无法编辑文章
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // 第二步：获取并校验文章 ID 参数
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        try {
            // 将字符串 ID 转为整数，调用 DAO 层查询文章信息
            int articleId = Integer.parseInt(idParam);
            ArticleDao articleDao = new ArticleDao();
            Article article = articleDao.findById(articleId);

            // 文章不存在则跳回首页
            if (article == null) {
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // 第三步：权限校验——作者本人或管理员才能编辑
            User loginUser = (User) session.getAttribute("loginUser");
            if (article.getAuthorId() != loginUser.getId() && !loginUser.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // 第四步：加载编辑页面所需的辅助数据（分类列表和已有配图）
            CategoryDao categoryDao = new CategoryDao();
            List<Category> categories = categoryDao.listAll();          // 所有分类，供下拉框渲染
            ArticleImageDao imageDao = new ArticleImageDao();
            List<ArticleImage> images = imageDao.listByArticle(articleId); // 该文章已有配图，供预览和删除

            // 第五步：将数据放入 request 域，转发到 JSP 页面渲染
            request.setAttribute("article", article);
            request.setAttribute("categories", categories);
            request.setAttribute("existingImages", images);
            request.getRequestDispatcher("/updateArticle.jsp").forward(request, response);

        } catch (NumberFormatException e) {
            // ID 参数不是合法整数，回首页
            response.sendRedirect(request.getContextPath() + "/index");
        }
    }

    /**
     * 处理 POST 请求：保存文章修改或删除指定配图。

     * 调用的外部类：
     *   - ArticleDao.findById(int)              ：查询文章是否存在
     *   - ArticleDao.updateArticle(Article)      ：更新文章记录
     *   - ArticleImageDao.getById(int)           ：查询配图是否存在
     *   - ArticleImageDao.deleteById(int)        ：删除指定配图
     *   - ArticleImageDao.addImage(ArticleImage) ：新增配图记录
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置请求编码为 UTF-8，确保中文标题和正文不会乱码
        request.setCharacterEncoding("UTF-8");

        // 第一步：登录校验
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        String action = request.getParameter("action");
        String idParam = request.getParameter("id");

        // ========== 分支一：删除配图操作 ==========
        // 前端通过 AJAX 或表单提交 action=deleteImage 来删除某张已有配图
        if ("deleteImage".equals(action)) {
            String imageIdStr = request.getParameter("imageId");
            if (imageIdStr != null) {
                try {
                    int imageId = Integer.parseInt(imageIdStr);
                    ArticleImageDao imageDao = new ArticleImageDao();

                    // 删除前做三重校验：配图是否存在 → 文章是否存在 → 当前用户是否有权限
                    ArticleImage img = imageDao.getById(imageId);
                    if (img != null) {
                        ArticleDao ad = new ArticleDao();
                        Article art = ad.findById(img.getArticleId());
                        User loginUser = (User) session.getAttribute("loginUser");
                        // 只有文章作者或管理员才能删除配图
                        if (art != null && (art.getAuthorId() == loginUser.getId() || loginUser.isAdmin())) {
                            imageDao.deleteById(imageId);
                        }
                    }
                } catch (NumberFormatException ignored) {
                    // imageId 不是合法整数，静默忽略（前端一般不会传非法值）
                }
            }
            // 删除完成后重定向回编辑页，让用户看到删除后的效果
            response.sendRedirect(request.getContextPath() + "/updateArticle?id=" + (idParam != null ? idParam : ""));
            return;
        }

        // ========== 分支二：保存文章修改（默认操作） ==========
        String title = request.getParameter("title");
        String content = request.getParameter("content");
        String categoryIdStr = request.getParameter("categoryId");

        // 必填参数缺失则跳回首页
        if (idParam == null || title == null || content == null) {
            response.sendRedirect(request.getContextPath() + "/index");
            return;
        }

        try {
            int articleId = Integer.parseInt(idParam);
            ArticleDao articleDao = new ArticleDao();
            Article article = articleDao.findById(articleId);

            // 文章不存在则跳回首页
            if (article == null) {
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // 权限校验：作者本人或管理员才能保存修改
            User loginUser = (User) session.getAttribute("loginUser");
            if (article.getAuthorId() != loginUser.getId() && !loginUser.isAdmin()) {
                response.sendRedirect(request.getContextPath() + "/index");
                return;
            }

            // 将表单提交的新值设置到 article 对象上（trim 去除首尾空格）
            article.setTitle(title.trim());
            article.setContent(content.trim());
            // 分类可选：有值就设置，没有就置为 null（表示未分类）
            if (categoryIdStr != null && !categoryIdStr.isEmpty()) {
                article.setCategoryId(Integer.parseInt(categoryIdStr));
            } else {
                article.setCategoryId(null);
            }

            // 调用 DAO 层更新数据库，updated 为 true 表示更新成功
            boolean updated = articleDao.updateArticle(article);

            if (updated) {
                // ===== 更新成功，处理新上传的图片 =====
                // 获取服务器上存放图片的物理目录（如 /webapp/article_images/）
                String webappRoot = getServletContext().getRealPath("/");
                File dir = new File(webappRoot != null ? webappRoot : System.getProperty("user.dir"), "article_images");
                if (!dir.exists()) dir.mkdirs();  // 目录不存在则创建

                ArticleImageDao imageDao = new ArticleImageDao();
                try {
                    int sortOrder = 0;  // 图片排序序号，从 0 开始递增
                    // 遍历 multipart 请求中的所有 Part（文件上传字段）
                    for (Part part : request.getParts()) {
                        // 只处理文件上传字段名称为 "images" 或 "image" 且有内容的 Part
                        if ((part.getName().equals("images") || part.getName().equals("image")) && part.getSize() > 0) {
                            // 从 Content-Disposition 头中提取原始文件名
                            String fileName = getSubmittedFileName(part);
                            if (fileName != null && !fileName.isEmpty()) {
                                // 为防止文件名冲突，用 UUID 重命名文件，保留原始扩展名
                                String ext = fileName.substring(fileName.lastIndexOf("."));
                                String savedName = UUID.randomUUID().toString() + ext;
                                // 将文件写入服务器磁盘
                                part.write(dir.getAbsolutePath() + File.separator + savedName);

                                // 在数据库中新增一条配图记录（关联文章 ID、存储路径、排序号）
                                ArticleImage image = new ArticleImage(articleId, "article_images/" + savedName, sortOrder++);
                                imageDao.addImage(image);
                            }
                        }
                    }
                } catch (Exception e) {
                    // 图片上传失败不影响文章更新结果，仅打印异常堆栈供排查
                    e.printStackTrace();
                }

                // 更新成功，重定向到文章详情页
                response.sendRedirect(request.getContextPath() + "/article?id=" + articleId);
            } else {
                // 数据库更新失败（如文章已被他人删除），设置错误信息并重新展示编辑页
                request.setAttribute("error", "更新失败");
                doGet(request, response);
            }

        } catch (NumberFormatException e) {
            // ID 或分类 ID 不是合法整数
            response.sendRedirect(request.getContextPath() + "/index");
        }
    }

    /**
     * 从 HTTP Part 的 Content-Disposition 请求头中解析出原始文件名。

     */
    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("Content-Disposition");
        if (header == null) return null;
        // 按分号分割头部字段，遍历寻找 filename 参数
        for (String token : header.split(";")) {
            token = token.trim();
            if (token.startsWith("filename")) {
                // 提取等号后面、引号中间的文件名字符串
                // 格式：filename="xxx.jpg"，所以从 = 后第2个字符开始，到倒数第1个字符结束
                return token.substring(token.indexOf('=') + 2, token.length() - 1);
            }
        }
        return null;
    }
}
