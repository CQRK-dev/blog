package com.blog.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.OutputStream;

/**
 * 图片展示控制器，URL 映射为 /showImage。

 * 核心功能：作为博客系统的"图片服务器"，接收前端传入的图片路径参数，
 * 从服务器磁盘读取对应的图片文件，并以正确的 MIME 类型（如 image/jpeg）
 * 输出到浏览器。解决了 JSP 页面中图片 src 直接写路径可能导致的路径问题。

 * @see jakarta.servlet.http.HttpServlet
 */
@WebServlet("/showImage")
public class ShowImageServlet extends HttpServlet {

    /**
     * 处理 GET 请求：根据 path 参数读取服务器磁盘上的图片文件并输出。

     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // 第一步：获取 path 参数（图片相对路径）
        String path = request.getParameter("path");
        if (path == null || path.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // 第二步：安全检查——防止路径遍历攻击（Path Traversal）
        if (path.contains("..") || path.contains("WEB-INF")) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        // 第三步：多级查找文件
        // StandardRoot 下 getRealPath("/") 可能返回 null，逐级尝试多个位置
        File file = null;

        String realPath = getServletContext().getRealPath("/");
        if (realPath != null) {
            file = new File(realPath, path);
        }

        if ((file == null || !file.exists() || !file.isFile())) {
            File f2 = new File(System.getProperty("user.dir"), path);
            if (f2.exists() && f2.isFile()) {
                file = f2;
            }
        }

        if ((file == null || !file.exists() || !file.isFile())) {
            File f3 = new File(path);
            if (f3.exists() && f3.isFile()) {
                file = f3;
            }
        }

        if (file == null || !file.exists() || !file.isFile()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        // 第五步：根据文件扩展名判断 MIME 类型（Content-Type 响应头）
        // 正确的 MIME 类型能告诉浏览器这是图片，而不是下载文件
        // toLowerCase() 确保无论原始文件名大小写如何都能正确匹配
        String fileName = file.getName().toLowerCase();
        String contentType;
        if (fileName.endsWith(".jpg") || fileName.endsWith(".jpeg")) {
            contentType = "image/jpeg";    // JPEG 图片（最常见）
        } else if (fileName.endsWith(".png")) {
            contentType = "image/png";     // PNG 图片（支持透明背景）
        } else if (fileName.endsWith(".gif")) {
            contentType = "image/gif";     // GIF 图片（支持动图）
        } else if (fileName.endsWith(".bmp")) {
            contentType = "image/bmp";     // BMP 位图（未压缩，文件较大）
        } else {
            contentType = "application/octet-stream";  // 未知类型，按通用二进制处理
        }

        // 设置响应头：MIME 类型和文件大小
        response.setContentType(contentType);
        response.setContentLengthLong(file.length());  // Content-Length 头，方便浏览器显示进度

        // 第六步：用 4KB 缓冲区流式输出图片数据
        // 使用 try-with-resources 语法，Java 编译器会自动在 finally 块中关闭流
        // 为什么不用一次性读取：大图片（数 MB）如果一次读入内存会造成内存浪费和 GC 压力
        try (FileInputStream fis = new FileInputStream(file);
             OutputStream os = response.getOutputStream()) {
            byte[] buffer = new byte[4096];  // 4KB 缓冲区，平衡 IO 次数和内存占用
            int bytesRead;
            // 循环读取直到文件末尾（read 返回 -1 表示 EOF）
            while ((bytesRead = fis.read(buffer)) != -1) {
                os.write(buffer, 0, bytesRead);  // 只写入实际读取的字节数
            }
            // try-with-resources 会自动调用 fis.close() 和 os.close()
        }
    }
}
