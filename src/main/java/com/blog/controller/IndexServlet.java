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
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 博客首页控制器，负责加载和展示网站首页的所有数据。
 =
 */
@WebServlet("/index")
public class IndexServlet extends HttpServlet {

    /**
     * 处理 GET 请求，完成首页数据加载与页面渲染。
    =
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        ArticleDao articleDao = new ArticleDao();
        CategoryDao categoryDao = new CategoryDao();

        try {
        /* ---- 1. 解析请求参数，决定查询模式（搜索/分类/全部） ---- */
        String categoryParam = request.getParameter("categoryId");
        String keyword = request.getParameter("keyword");

        List<Article> articles;

        if (keyword != null && !keyword.trim().isEmpty()) {
            // 分支一：按关键词模糊搜索 —— 用户可能在搜索框输入了内容
            // 调用 ArticleDao.searchByKeyword() 方法，该方法内部使用 SQL LIKE
            // 语句对文章标题和正文进行模糊匹配，返回匹配的文章列表
            articles = articleDao.searchByKeyword(keyword.trim());
            // 将关键词回显到页面，方便用户知道自己正在搜索什么
            request.setAttribute("keyword", keyword.trim());
        } else if (categoryParam != null && !categoryParam.isEmpty()) {
            // 分支二：按分类 ID 过滤 —— 用户点击了某个分类链接
            try {
                articles = articleDao.listByCategory(Integer.parseInt(categoryParam));
            } catch (NumberFormatException e) {
                // 防御性编程：如果 categoryId 不是合法数字（比如被手动篡改），
                // 则降级为展示全部文章，避免页面崩溃
                articles = articleDao.listAll();
            }
        } else {
            // 分支三（默认）：没有任何筛选条件，展示全部文章
            // 这是用户直接访问首页时的正常路径
            articles = articleDao.listAll();
        }

        /* ---- 2. 为每篇文章确定封面图 ---- */
        // 由于文章可能没有专门上传封面图，需要一种兜底策略：
        // 第一优先级：使用用户通过编辑器上传到 article_images 表的封面图
        // 第二优先级：从文章 HTML 正文中提取第一张非 base64 图片作为封面
        // 这样保证每篇文章在列表页都能显示一张封面图，提升视觉效果
        ArticleImageDao imageDao = new ArticleImageDao();
        // Map<文章ID, 封面图路径>：存储专门上传的封面图
        Map<Integer, String> articleImages = new HashMap<>();
        // Map<文章ID, 封面图路径>：存储从正文中提取的图片
        Map<Integer, String> contentImages = new HashMap<>();

        // 编译正则表达式：匹配 HTML 中 <img> 标签的 src 属性值
        // 模式说明：匹配 <img 开头，中间有任意属性，然后是 src="..." 或 src='...'
        // 使用 Pattern.CASE_INSENSITIVE 忽略大小写，因为 HTML 标签不区分大小写
        Pattern imgPattern = Pattern.compile(
                "<img\\s+[^>]*src\\s*=\\s*[\"']([^\"']+)[\"']",
                Pattern.CASE_INSENSITIVE);

        // 遍历每篇文章，逐一确定其封面图
        for (Article a : articles) {
            // 尝试方案一：查询该文章是否有专门上传的封面图
            // getFirstImage 返回该文章的第一张配图（sort_order 最小的那张）
            ArticleImage firstImage = imageDao.getFirstImage(a.getId());
            if (firstImage != null) {
                // 找到专门上传的封面图，直接使用
                articleImages.put(a.getId(), firstImage.getImagePath());
            } else if (a.getContent() != null && a.getContent().length() > 0) {
                // 方案二：文章没有专门上传封面图，但有正文内容，
                // 尝试从正文 HTML 中提取第一张有效图片作为封面
                Matcher m = imgPattern.matcher(a.getContent());
                while (m.find()) {
                    String src = m.group(1);
                    // 跳过以下无效图片：
                    // 1. data: 开头的 —— 这是 base64 内嵌图片（通常是表情包等小图标）
                    // 2. 路径过短的 —— 可能是占位符或无效路径
                    if (src != null && !src.startsWith("data:") && src.length() > 2) {
                        contentImages.put(a.getId(), src);
                        break; // 只取第一张有效图片
                    }
                }
            }
        }

        /* ---- 3. 查询全部分类列表 ---- */
        // 分类列表用于页面侧边栏/导航栏，让用户可以按分类浏览文章
        List<Category> categories = categoryDao.listAll();

        /* ---- 4. 如果是已登录用户，额外查询个人统计数据 ---- */
        // 这些数据用于在首页顶部或个人面板展示：我的文章数、获赞数、收藏数
        HttpSession session = request.getSession(false);
        if (session != null && session.getAttribute("loginUser") != null) {
            // 用户已登录，从 Session 中取出登录用户对象
            User loginUser = (User) session.getAttribute("loginUser");
            LikeDao likeDao = new LikeDao();
            FavoriteDao favoriteDao = new FavoriteDao();

            // 查询用户发表的文章总数
            request.setAttribute("articleCount", articleDao.countByAuthor(loginUser.getId()));
            // 查询用户所有文章收到的点赞总数（跨所有文章汇总）
            request.setAttribute("likeCount", likeDao.countReceivedByAuthor(loginUser.getId()));
            // 查询用户收藏的文章总数
            request.setAttribute("favoriteCount", favoriteDao.countByUser(loginUser.getId()));
        }

        /* ---- 5. 将所有数据放入 request 属性，转发给 JSP 渲染 ---- */
        request.setAttribute("articles", articles);
        request.setAttribute("categories", categories);
        request.setAttribute("articleImages", articleImages);
        request.setAttribute("contentImages", contentImages);
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("articles", java.util.Collections.emptyList());
            request.setAttribute("categories", java.util.Collections.emptyList());
            request.setAttribute("articleImages", new java.util.HashMap<>());
            request.setAttribute("contentImages", new java.util.HashMap<>());
            request.setAttribute("error", "数据加载失败，请稍后重试");
        }
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}
