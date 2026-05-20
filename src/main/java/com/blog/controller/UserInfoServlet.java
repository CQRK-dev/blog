package com.blog.controller;

import com.blog.dao.UserDao;
import com.blog.model.User;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;

/**
 * 用户信息查询接口，为前端页面提供 JSON 格式的用户数据。

 */
@WebServlet("/userInfo")
public class UserInfoServlet extends HttpServlet {

    /**
     * 处理用户信息查询的 GET 请求。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 创建 UserDao 实例，负责与数据库交互查询用户数据
        UserDao userDao = new UserDao();

        // 设置响应内容类型为 JSON，编码为 UTF-8，确保中文不乱码
        response.setContentType("application/json;charset=UTF-8");
        PrintWriter out = response.getWriter();

        // 获取请求参数 "ids"，该参数为逗号分隔的用户 ID 列表字符串
        String idsParam = request.getParameter("ids");

        // 分支判断：根据 ids 参数是否存在来决定使用哪种查询模式
        if (idsParam != null && !idsParam.trim().isEmpty()) {
            // ────────── 分支一：按 ID 列表查询指定用户 ──────────
            // 前端可能传入了类似 "1,2,3" 的字符串，需要解析并逐个查库
            writeUsers(out, userDao, idsParam, request);
        } else {
            // ────────── 分支二：查询全部用户（用于账号切换器） ──────────
            // 从数据库获取系统中所有注册用户的列表
            List<User> allUsers = userDao.getAllUsers();

            // 获取当前会话中的登录用户信息，用于跳过当前用户
            // 账号切换器不需要显示"自己"，因为不能切换到已经登录的账号
            HttpSession session = request.getSession(false);
            int currentUserId = -1; // 默认 -1 表示未登录，-1 不会匹配任何真实用户 ID
            if (session != null && session.getAttribute("loginUser") != null) {
                // 从 session 中取出登录用户对象，获取其 ID
                currentUserId = ((User) session.getAttribute("loginUser")).getId();
            }

            // 手动拼接 JSON 数组的开头左方括号
            out.write("[");

            // first 标志位用于控制逗号分隔：
            // 第一个元素前不加逗号，后续元素前需要加逗号以符合 JSON 数组语法
            boolean first = true;

            // 遍历所有用户，逐个输出为 JSON 对象
            for (User user : allUsers) {
                // 跳过当前登录用户：账号切换器不需要显示自己
                if (user.getId() == currentUserId) continue;

                // 如果不是第一个元素，先输出一个逗号分隔符
                if (!first) out.write(",");

                // 将当前用户对象序列化为 JSON 格式并写入输出流
                writeUserJson(out, user);

                // 标记已经输出了至少一个元素
                first = false;
            }

            // JSON 数组的结尾右方括号
            out.write("]");
        }
    }

    /**
     * 根据逗号分隔的 ID 字符串，从数据库中批量查询用户并以 JSON 数组格式输出。

     */
    private void writeUsers(PrintWriter out, UserDao userDao, String idsParam, HttpServletRequest request) {
        // 将逗号分隔的 ID 字符串拆分成字符串数组
        // 例如 "1,2,3" → ["1", "2", "3"]
        String[] ids = idsParam.split(",");

        // JSON 数组开头
        out.write("[");

        // first 标志位：控制 JSON 数组元素间的逗号输出
        boolean first = true;

        // 遍历每个 ID 字符串，逐个查询并输出
        for (String idStr : ids) {
            try {
                // 去除前后空格后转换为整数
                int id = Integer.parseInt(idStr.trim());

                // 调用 DAO 层按主键查询用户
                User user = userDao.findById(id);

                // 仅当用户确实存在时才输出
                if (user != null) {
                    // 非首元素加逗号分隔符
                    if (!first) out.write(",");

                    // 输出单个用户的 JSON 对象
                    writeUserJson(out, user);

                    // 标记已输出过元素
                    first = false;
                }
                // 如果 user 为 null（ID 不存在于数据库），静默跳过，不输出任何内容
            } catch (NumberFormatException ignored) {
                // ID 格式非法（例如包含字母），捕获异常后静默跳过
                // 不使用日志是因为无效 ID 属于正常业务场景（前端可能误传参数）
            }
        }

        // JSON 数组结尾
        out.write("]");
    }

    /**
     * 将单个 {@link User} 对象序列化为 JSON 格式字符串并写入输出流。

     */
    private void writeUserJson(PrintWriter out, User user) {
        out.write("{");
        out.write("\"id\":" + user.getId() + ",");
        out.write("\"username\":\"" + escapeJson(user.getUsername()) + "\",");
        // avatarPath 可能为 null（用户未上传头像），null 时输出空字符串
        out.write("\"avatarPath\":\"" + (user.getAvatarPath() != null ? escapeJson(user.getAvatarPath()) : "") + "\",");
        // role 可能为 null，null 时默认当作普通用户 "user" 处理
        out.write("\"role\":\"" + escapeJson(user.getRole() != null ? user.getRole() : "user") + "\"");
        out.write("}");
    }

    /**
     * 对字符串进行 JSON 转义处理，确保输出到 JSON 中的字符串不会破坏 JSON 结构。

     */
    private String escapeJson(String s) {
        // 防御性处理：如果字符串为 null，返回空字符串，避免 NullPointerException
        if (s == null) return "";

        // 先替换反斜杠，再替换双引号
        // 顺序很重要：必须先转义反斜杠，否则新插入的反斜杠会被后续的双引号替换影响
        return s.replace("\\", "\\\\").replace("\"", "\\\"");
    }
}
