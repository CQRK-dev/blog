package com.blog.controller;

import com.blog.dao.ArticleDao;
import com.blog.dao.ArticleImageDao;
import com.blog.model.Article;
import com.blog.model.ArticleImage;
import com.blog.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 删除文章配图的 AJAX 接口控制器，URL 映射为 /deleteArticleImage。
 *
 * 核心功能：提供独立的配图删除能力，前端通过 AJAX 异步调用此接口删除单张配图，
 * 无需刷新整个页面。返回 JSON 格式的响应，方便前端 JavaScript 处理结果。
 *
 * 安全设计——三重权限校验（按顺序依次检查）：
 *   第一重：登录校验——检查 session 中是否有 loginUser，未登录返回 {"ok":false,"error":"未登录"}
 *   第二重：存在性校验——通过 ArticleImageDao.getById() 确认配图记录存在，不存在返回错误
 *   第三重：权限校验——通过配图关联到文章，再比对文章作者与当前用户，只有作者或管理员才能删除
 *   三重校验的设计原则是"纵深防御"：即使前端做了按钮隐藏，服务端仍必须独立校验，
 *   防止恶意用户通过直接构造 HTTP 请求绕过前端限制。
 *
 * 响应格式（Content-Type: application/json;charset=UTF-8）：
 *   成功：{"ok":true}
 *   失败：{"ok":false,"error":"错误原因描述"}
 *
 * 依赖的外部类：
 *   - ArticleImageDao.getById(int)    ：根据 ID 查询配图记录
 *   - ArticleImageDao.deleteById(int) ：从数据库删除配图记录
 *   - ArticleDao.findById(int)        ：根据 ID 查询文章（用于权限校验）
 *
 * 注意：此接口仅删除数据库中的配图记录，不删除服务器磁盘上的物理文件。
 * 如需清理磁盘文件可在后续版本中通过定时任务实现。
 *
 * @see ArticleImageDao 配图数据访问层
 * @see ArticleDao 文章数据访问层
 * @see UpdateArticleServlet 文章编辑页中也有配图删除功能
 */
@WebServlet("/deleteArticleImage")
public class DeleteArticleImageServlet extends HttpServlet {

    /**
     * 处理 POST 请求：根据传入的 imageId 参数删除指定的文章配图记录。
     *
     * 参数：
     *   request  - 必须包含参数 imageId（要删除的配图 ID，整数），通过表单或 AJAX 提交
     *   response - 响应对象，设置 JSON 内容类型后写入结果字符串
     *
     * 返回值：无（通过 response.getWriter() 直接输出 JSON 字符串）
     *   - 成功时写入：{"ok":true}
     *   - 失败时写入：{"ok":false,"error":"具体原因"},
     *     可能的 error 值有："未登录"、"缺少参数"、"参数格式错误"、"图片不存在"、"无权限"
     *
     * 调用的外部类（按调用顺序）：
     *   1. ArticleImageDao.getById(int) —— 查询配图是否存在
     *   2. ArticleDao.findById(int) —— 查询配图所属的文章（用于权限判断）
     *   3. ArticleImageDao.deleteById(int) —— 执行删除操作
     *
     * 为什么只用 POST 不用 GET：
     *   HTTP 规范中，GET 请求应该是幂等的、只读的，而删除操作会改变服务端状态，
     *   所以使用 POST 更符合 RESTful 语义。同时 POST 可以防止浏览器预加载或搜索引擎
     *   爬虫意外触发删除操作。
     */
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置响应内容类型为 JSON，并指定 UTF-8 编码防止中文乱码
        response.setContentType("application/json;charset=UTF-8");
        HttpSession session = request.getSession(false);

        // ===== 第一重校验：登录状态 =====
        // 未登录用户无权进行任何操作，直接返回 JSON 错误信息
        if (session == null || session.getAttribute("loginUser") == null) {
            response.getWriter().write("{\"ok\":false,\"error\":\"未登录\"}");
            return;
        }

        // ===== 参数校验：imageId 是否传入且非空 =====
        String imageIdStr = request.getParameter("imageId");
        if (imageIdStr == null || imageIdStr.trim().isEmpty()) {
            response.getWriter().write("{\"ok\":false,\"error\":\"缺少参数\"}");
            return;
        }

        try {
            // 将字符串 ID 转为整数
            int imageId = Integer.parseInt(imageIdStr.trim());
            ArticleImageDao imageDao = new ArticleImageDao();

            // ===== 第二重校验：配图是否存在 =====
            ArticleImage img = imageDao.getById(imageId);
            if (img == null) {
                response.getWriter().write("{\"ok\":false,\"error\":\"图片不存在\"}");
                return;
            }

            // ===== 第三重校验：权限校验 =====
            // 通过配图所属的文章 ID 查出文章，再比对文章作者与当前登录用户
            ArticleDao articleDao = new ArticleDao();
            Article art = articleDao.findById(img.getArticleId());
            User loginUser = (User) session.getAttribute("loginUser");

            // 如果文章不存在（异常情况），或者当前用户既不是作者也不是管理员，则拒绝操作
            if (art == null || (art.getAuthorId() != loginUser.getId() && !loginUser.isAdmin())) {
                response.getWriter().write("{\"ok\":false,\"error\":\"无权限\"}");
                return;
            }

            // ===== 三重校验全部通过，执行删除 =====
            imageDao.deleteById(imageId);
            response.getWriter().write("{\"ok\":true}");

        } catch (NumberFormatException e) {
            // imageId 不是合法的整数格式（如传入 "abc"）
            response.getWriter().write("{\"ok\":false,\"error\":\"参数格式错误\"}");
        }
    }
}
