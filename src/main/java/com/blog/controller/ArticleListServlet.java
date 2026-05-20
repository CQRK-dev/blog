package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.ArticleImageDao;
import com.blog.dao.CategoryDao;
import com.blog.model.Article;
import com.blog.model.ArticleImage;
import com.blog.model.Category;
import com.blog.model.PageBean;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 【全部文章列表控制器】
 *
 * 通俗理解：当你在浏览器里访问 "/articleList?page=2&categoryId=3" 时，
 * 这个 Servlet 就负责：
 *   1. 读懂你传的参数（第几页？哪个分类？哪个作者？搜索啥？）
 *   2. 去数据库查对应的文章（只查当前页的 12 篇，不是全部）
 *   3. 算出总共有多少页
 *   4. 把这些数据打包好，交给 articleList.jsp 去渲染
 *
 * 分页的核心思想：数据库里有 50 篇文章，每页显示 12 篇。
 *   第 1 页 → 取第 1~12 篇
 *   第 2 页 → 取第 13~24 篇（offset=12, limit=12）
 *   第 3 页 → 取第 25~36 篇（offset=24, limit=12）
 *   ...
 */
@WebServlet("/articleList")
public class ArticleListServlet extends HttpServlet {

    /** 每页显示的文章数量：12 篇（前端以 3 列 × 4 行的网格布局展示） */
    private static final int PAGE_SIZE = 12;

    /**
     * 处理 GET 请求：根据筛选条件分页查询文章列表。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ========== 第 1 步：解析前端传来的参数 ==========
        // 如果参数没传或格式不对，就用默认值
        int currentPage = parseIntParam(request.getParameter("page"), 1);  // 默认第 1 页
        Integer categoryId = parseIntegerParam(request.getParameter("categoryId"));  // 可为空
        Integer userId = parseIntegerParam(request.getParameter("userId"));  // 可为空
        String search = request.getParameter("search");  // 搜索关键词
        if (search != null && (search = search.trim()).isEmpty()) search = null;

        // ========== 第 2 步：根据参数查数据库 ==========
        ArticleDao articleDao = new ArticleDao();
        CategoryDao categoryDao = new CategoryDao();
        ArticleImageDao imageDao = new ArticleImageDao();

        // 计算偏移量：第 2 页 → offset = (2-1) × 12 = 12，跳过前 12 条
        int offset = (currentPage - 1) * PAGE_SIZE;
        List<Article> articles;
        int totalCount;

        // --- 路由选择：根据不同的筛选参数调用不同的 DAO 查询方法 ---
        // 每个分支都需要同时获取"当前页数据"和"总条数"，前者用于展示，后者用于计算总页数
        if (categoryId != null) {
            // 按分类筛选：只显示某个分类下的文章
            articles = articleDao.findByCategory(offset, PAGE_SIZE, categoryId);
            totalCount = articleDao.getTotalCountByCategory(categoryId);
        } else if (userId != null) {
            // 按作者筛选：只显示某位用户写的文章
            articles = articleDao.findByUser(offset, PAGE_SIZE, userId);
            totalCount = articleDao.getTotalCountByUser(userId);
        } else if (search != null) {
            // 关键词搜索：在文章标题和正文中模糊匹配
            articles = articleDao.findBySearch(offset, PAGE_SIZE, search);
            totalCount = articleDao.getTotalCountBySearch(search);
        } else {
            // 默认：无筛选条件，查询全部文章
            articles = articleDao.findByPage(offset, PAGE_SIZE);
            totalCount = articleDao.getTotalCount();
        }

        // ========== 第 3 步：为每篇文章提取封面图片 ==========
        // 两个 Map 分别存储不同类型的封面图来源（Key: 文章ID, Value: 图片路径）
        // - articleImages: 用户专门上传的封面图（优先级最高）
        // - contentImages: 从正文 HTML 中提取的第一张外部图片（备用方案）
        Map<Integer, String> articleImages = new HashMap<>();
        Map<Integer, String> contentImages = new HashMap<>();
        // 编译正则表达式：匹配 <img> 标签的 src 属性值
        // 示例：<img src="https://example.com/photo.jpg" alt="..."> → 捕获 "https://example.com/photo.jpg"
        Pattern imgPattern = Pattern.compile(
            "<img\\s+[^>]*src\\s*=\\s*[\"']([^\"']+)[\"']",
            Pattern.CASE_INSENSITIVE); // 不区分大小写，兼容 <IMG> 和 <img>
        for (Article a : articles) {
            // 策略一：优先使用用户专门上传的封面图
            ArticleImage first = imageDao.getFirstImage(a.getId());
            if (first != null) {
                articleImages.put(a.getId(), first.getImagePath());
            } else if (a.getContent() != null && !a.getContent().isEmpty()) {
                // 策略二：封面图不存在时，从文章正文 HTML 中提取第一张有效的外部图片
                Matcher m = imgPattern.matcher(a.getContent());
                while (m.find()) {
                    String src = m.group(1); // 正则捕获组1：图片 URL
                    // 过滤掉无效的图片：base64 内嵌图（data:开头）和路径过短的
                    if (src != null && !src.startsWith("data:") && src.length() > 2) {
                        contentImages.put(a.getId(), src);
                        break; // 找到第一张有效图片即停止
                    }
                }
            }
        }

        // ========== 第 4 步：构建 PageBean（分页数据对象）==========
        // PageBean 内部会计算出总页数 = ceil(totalCount / PAGE_SIZE)
        // 同时生成页码按钮列表（如 [1, 2, 3, ..., 10]），前端直接遍历即可渲染分页组件
        PageBean<Article> pageBean = new PageBean<>(currentPage, PAGE_SIZE, totalCount, articles);
        // 获取全部分类列表，供顶部筛选导航标签使用
        List<Category> categories = categoryDao.listAll();

        // 将数据放入 request Attribute，前端 JSP 通过 EL 表达式 ${...} 读取
        request.setAttribute("pageBean", pageBean);          // 分页数据对象（含当前页文章列表、总条数、总页数、页码数组）
        request.setAttribute("categories", categories);       // 全部分类列表（顶部筛选标签用）
        request.setAttribute("articleImages", articleImages); // 用户上传的封面图（优先级高）
        request.setAttribute("contentImages", contentImages); // 从正文中提取的图片（备用封面）
        request.setAttribute("_pgBase", request.getContextPath() + "/articleList"); // 分页组件基础 URL
        request.setAttribute("_pgNumbers", pageBean.getPageNumbers()); // 页码按钮数组

        // ========== 第 5 步：构建分页 URL 的查询参数字符串 ==========
        // 将除 "page" 以外的所有筛选参数拼成查询字符串，如 "categoryId=3&search=Java&"
        // 前端分页组件会取 _pgQs 再拼接 "page=N"，最终生成完整链接：
        //   /blog/articleList?categoryId=3&search=Java&page=2
        StringBuilder qs = new StringBuilder();
        if (categoryId != null) qs.append("categoryId=").append(categoryId).append("&");
        if (userId != null) qs.append("userId=").append(userId).append("&");
        // 搜索关键词需要 URL 编码，防止中文或特殊字符导致链接失效
        if (search != null) qs.append("search=").append(java.net.URLEncoder.encode(search, "UTF-8")).append("&");
        request.setAttribute("_pgQs", qs.toString());

        // ========== 第 6 步：设置页面标题和筛选信息 ==========
        // 根据不同的筛选类型，设置相应的页面标题属性，JSP 据此显示"分类：Java"或"搜索：Spring"等
        if (categoryId != null) {
            // 按分类筛选：需要显示当前分类的名称
            request.setAttribute("filterType", "category");
            request.setAttribute("filterValue", categoryId);
            // 遍历分类列表找到匹配的分类名称
            for (Category c : categories) {
                if (c.getId() == categoryId) { request.setAttribute("filterName", c.getName()); break; }
            }
        } else if (search != null) {
            // 按关键词搜索：显示搜索关键词
            request.setAttribute("filterType", "search");
            request.setAttribute("search", search);
        }
        // 注意：按用户（作者）筛选时无特殊标题设置，JSP 自行处理

        // 转发到 articleList.jsp，由 JSP 负责渲染 HTML 页面
        request.getRequestDispatcher("/articleList.jsp").forward(request, response);
    }

    /**
     * 安全地将字符串参数转换为 int 类型。
     */
    private int parseIntParam(String val, int defaultVal) {
        if (val == null || val.isEmpty()) return defaultVal;
        try { int v = Integer.parseInt(val); return v < 1 ? defaultVal : v; }
        catch (NumberFormatException e) { return defaultVal; }
    }

    /**
     * 安全地将字符串参数转换为 Integer 包装类型。


     */
    private Integer parseIntegerParam(String val) {
        if (val == null || val.isEmpty()) return null;
        try { return Integer.parseInt(val); }
        catch (NumberFormatException e) { return null; }
    }
}
