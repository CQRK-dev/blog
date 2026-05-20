package com.blog.controller;

import com.blog.dao.UserDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 用户名查重校验接口，用于注册页面检查用户名是否已被占用。
 *

 */
@WebServlet("/checkUsername")
public class CheckUsernameServlet extends HttpServlet {

    /**
     * 处理前端发起的用户名查重校验请求。
     *
     * <h3>校验流程（三级校验）</h3>
     *

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 设置响应内容类型为 JSON，指定 UTF-8 编码防止中文乱码
        response.setContentType("application/json;charset=UTF-8");

        // ────────── 第一级校验：空值检查 ──────────
        // 获取请求参数中的用户名
        String username = request.getParameter("username");

        // 检查用户名是否为 null、空字符串或纯空白字符
        if (username == null || username.trim().isEmpty()) {
            // 用户名为空，返回错误信息，ok 为 false 表示不可用
            response.getWriter().write("{\"ok\":false,\"error\":\"用户名不能为空\"}");
            return; // 提前返回，不再执行后续校验逻辑
        }

        // ────────── 第二级校验：长度检查 ──────────
        // 去除首尾空白字符，因为 " zhangsan " 应该视为 "zhangsan"
        username = username.trim();

        // 长度必须在 2~20 个字符之间
        // 短于 2 个字符：太短缺乏辨识度
        // 长于 20 个字符：可能破坏页面布局，且数据库中 username 字段长度有限制
        if (username.length() < 2 || username.length() > 20) {
            response.getWriter().write("{\"ok\":false,\"error\":\"用户名需在2-20个字符之间\"}");
            return; // 提前返回
        }

        // ────────── 第三级校验：数据库查重 ──────────
        // 创建 UserDao 实例，准备查询数据库
        UserDao userDao = new UserDao();

        // 调用 findByUsername 方法在数据库中查找相同用户名的记录
        // 如果返回的 User 对象不为 null，说明该用户名已被其他人注册
        boolean exists = userDao.findByUsername(username) != null;

        // 根据数据库查询结果返回不同的响应
        if (exists) {
            // 用户名已被注册，返回失败信息和具体错误原因
            response.getWriter().write("{\"ok\":false,\"error\":\"用户名已被注册\"}");
        } else {
            // 用户名可用！返回成功标识，前端可以放行注册
            response.getWriter().write("{\"ok\":true}");
        }
    }
}
