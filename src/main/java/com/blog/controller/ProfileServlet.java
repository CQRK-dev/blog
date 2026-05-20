package com.blog.controller;

import com.blog.dao.*;
import com.blog.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;
import java.io.File;
import java.io.IOException;
import java.util.List;
import java.util.UUID;

/**
 * 个人中心（个人资料页）控制器，负责展示和编辑用户的个人信息。

 */
@WebServlet("/profile")
@MultipartConfig(fileSizeThreshold = 1024 * 1024, maxFileSize = 1024 * 1024 * 5, maxRequestSize = 1024 * 1024 * 10)
public class ProfileServlet extends HttpServlet {

    /**
     * 处理 GET 请求：展示个人中心页面。
     *
     * <p>本方法负责两件事：
     * 一是确保 Session 中的用户信息是最新的（从数据库刷新），
     * 二是加载所有需要在个人中心页面展示的统计数据。</p>

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User loginUser = (User) session.getAttribute("loginUser");

        try {
            UserDao userDao = new UserDao();
            User freshUser = userDao.findById(loginUser.getId());
            if (freshUser != null) {
                session.setAttribute("loginUser", freshUser);
            }

            loadStats(request, loginUser.getId());
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "数据加载失败，请稍后重试");
        }

        request.getRequestDispatcher("/profile.jsp").forward(request, response);
    }

    /**
     * 处理 POST 请求：根据 {@code action} 参数执行修改个人信息、修改密码或上传头像。

     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");

        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("loginUser") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        User loginUser = (User) session.getAttribute("loginUser");

        String action = request.getParameter("action");
        UserDao userDao = new UserDao();

        try {
        if ("updateInfo".equals(action)) {
            String username = request.getParameter("username");
            String email = request.getParameter("email");

            // 校验用户名不能为空
            if (username != null && !username.trim().isEmpty()) {
                // 检查新用户名是否已经被其他用户占用
                // 注意：这里允许用户「不改名」（即新用户名与旧用户名相同）
                User exist = userDao.findByUsername(username.trim());
                if (exist != null && exist.getId() != loginUser.getId()) {
                    // 用户名被他人占用，设置错误提示
                    request.setAttribute("error", "用户名已被使用");
                } else {
                    // 用户名可用，更新用户信息
                    loginUser.setUsername(username.trim());
                    loginUser.setEmail(email != null ? email.trim() : "");
                    userDao.updateUser(loginUser);
                    // 将更新后的用户对象写回 Session
                    session.setAttribute("loginUser", loginUser);
                    request.setAttribute("success", "个人信息已更新");
                }
            }
        // ============== 操作二：修改密码 ==============
        } else if ("updatePassword".equals(action)) {
            String oldPwd = request.getParameter("oldPassword");
            String newPwd = request.getParameter("newPassword");
            String confirmPwd = request.getParameter("confirmPassword");

            // 校验一：原密码是否正确
            if (oldPwd == null || !oldPwd.equals(loginUser.getPassword())) {
                request.setAttribute("error", "原密码错误");
            // 校验二：新密码不能为空
            } else if (newPwd == null || newPwd.trim().isEmpty()) {
                request.setAttribute("error", "新密码不能为空");
            // 校验三：两次输入的新密码必须一致
            } else if (!newPwd.equals(confirmPwd)) {
                request.setAttribute("error", "两次输入的密码不一致");
            } else {
                // 所有校验通过，执行密码修改
                userDao.updatePassword(loginUser.getId(), newPwd.trim());
                // 同步更新 Session 中的用户对象
                loginUser.setPassword(newPwd.trim());
                session.setAttribute("loginUser", loginUser);
                request.setAttribute("success", "密码已修改");
            }
        // ============== 操作三：上传头像 ==============
        } else if ("uploadAvatar".equals(action)) {
            try {
                // 从 multipart 请求中获取头像文件部件
                Part avatarPart = request.getPart("avatar");
                if (avatarPart != null && avatarPart.getSize() > 0) {
                    // 解析上传文件的原始文件名
                    String fileName = getSubmittedFileName(avatarPart);
                    if (fileName != null && !fileName.isEmpty()) {
                        // 提取文件扩展名并转为小写，用于格式校验
                        String ext = fileName.substring(fileName.lastIndexOf(".")).toLowerCase();
                        // 白名单校验：只允许常见的图片格式
                        if (!ext.matches("\\.(jpg|jpeg|png|gif|bmp|webp)$")) {
                            request.setAttribute("error", "仅支持 jpg/png/gif/bmp/webp 格式");
                        } else {
                            // 构建上传目录路径（优先 webapp，备选项目根目录）
                            String webappRoot = getServletContext().getRealPath("/");
                            File uploadDirFile = new File(webappRoot != null ? webappRoot : System.getProperty("user.dir"), "头像");
                            String uploadDir = uploadDirFile.getAbsolutePath();
                            // 确保目录存在，不存在则递归创建
                            new File(uploadDir).mkdirs();
                            // 用 UUID 生成唯一文件名，避免重名覆盖
                            String savedName = UUID.randomUUID().toString() + ext;
                            // 将上传的文件写入服务器磁盘
                            avatarPart.write(uploadDir + File.separator + savedName);
                            // 构建相对路径用于存库和前端展示
                            String avatarPath = "头像/" + savedName;
                            // 更新数据库中的头像路径
                            userDao.updateAvatar(loginUser.getId(), avatarPath);
                            // 同步更新 Session 中的用户对象
                            loginUser.setAvatarPath(avatarPath);
                            session.setAttribute("loginUser", loginUser);
                            request.setAttribute("success", "头像已更新");
                        }
                    }
                } else {
                    // 用户没有选择文件就点了上传
                    request.setAttribute("error", "请选择头像文件");
                }
            } catch (Exception e) {
                // 捕获所有异常（文件 I/O 异常、Servlet 异常等），
                // 打印堆栈便于排查问题，同时给用户一个友好的提示
                e.printStackTrace();
                request.setAttribute("error", "头像上传失败");
            }
        }

        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("error", "操作失败，请稍后重试");
        }
        // 所有操作完成后，重新加载统计数据并渲染页面
        loadStats(request, loginUser.getId());
        request.getRequestDispatcher("/profile.jsp").forward(request, response);
    }

    /**
     * 加载当前用户的个人统计数据，并放入 request 属性中供 JSP 渲染。

     */
    private void loadStats(HttpServletRequest request, int userId) {
        try {
            ArticleDao articleDao = new ArticleDao();
            LikeDao likeDao = new LikeDao();
            FavoriteDao favDao = new FavoriteDao();

            List<com.blog.model.Article> myArticles = articleDao.listByAuthor(userId);

            int totalReads = 0;
            int totalComments = 0;
            for (com.blog.model.Article a : myArticles) {
                totalReads += a.getReadCount();
                totalComments += a.getCommentCount();
            }

            request.setAttribute("statArticles", articleDao.countByAuthor(userId));
            request.setAttribute("statLikes", likeDao.countReceivedByAuthor(userId));
            request.setAttribute("statFavs", favDao.countByUser(userId));
            request.setAttribute("statReads", totalReads);
            request.setAttribute("statComments", totalComments);

            request.setAttribute("myArticles", myArticles);
            request.setAttribute("favorites", favDao.listFavoritesByUser(userId));
            request.setAttribute("likedArticles", likeDao.listLikedArticles(userId));
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("statArticles", 0);
            request.setAttribute("statLikes", 0);
            request.setAttribute("statFavs", 0);
            request.setAttribute("statReads", 0);
            request.setAttribute("statComments", 0);
        }
    }

    /**
     * 从 HTTP 文件上传部件（Part）的 Content-Disposition 请求头中

     */
    private String getSubmittedFileName(Part part) {
        String header = part.getHeader("Content-Disposition");
        if (header == null) return null;
        // 按分号分割 Content-Disposition 头的内容
        for (String token : header.split(";")) {
            token = token.trim();
            // 找到以 "filename" 开头的键值对
            if (token.startsWith("filename")) {
                // 提取 filename 的值（去掉 "filename=" 前缀和两边的引号）
                return token.substring(token.indexOf('=') + 2, token.length() - 1);
            }
        }
        return null;
    }
}
