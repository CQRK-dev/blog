package com.blog.controller;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import javax.imageio.ImageIO;
import java.awt.*;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.OutputStream;
import java.util.Random;

/**
 * 图形验证码控制器（Servlet）。
 *
 * <h2>URL 路径</h2>
 * 映射到 {@code /captcha}（由 {@code @WebServlet("/captcha")} 注解配置）。
 *
 * <h2>核心职责</h2>
 * 动态生成一张包含 4 位随机字符（大写字母 + 数字，排除易混淆字符如 0/O/1/I）
 * 的 PNG 格式验证码图片，并将验证码原文存入当前用户的 HttpSession，供后续
 * 登录、注册等环节校验使用。
 *
 * <h2>生成流程（doGet 方法）</h2>
 * <ol>
 *   <li>随机生成 4 位字符，存入 {@link StringBuilder}。</li>
 *   <li>将验证码原文写入 {@link HttpSession}，Key 为 {@code "captcha"}。</li>
 *   <li>创建 120×44 像素的 {@link BufferedImage} 画布。</li>
 *   <li>绘制浅灰背景（RGB 248, 248, 248）+ 边框（RGB 220, 220, 220）。</li>
 *   <li>以随机颜色、随机纵向偏移逐个绘制 4 个字符，增加机器识别难度。</li>
 *   <li>绘制 4 条随机灰色干扰线，进一步防止 OCR 自动识别。</li>
 *   <li>设置 HTTP 响应头禁止浏览器缓存（{@code Cache-Control: no-store} 等）。</li>
 *   <li>通过 {@link ImageIO#write} 将图片以 PNG 格式写入响应输出流。</li>
 * </ol>
 *
 * <h2>静态初始化块</h2>
 * 设置 {@code java.awt.headless=true}，确保在无图形界面的服务器环境
 * （如 Linux 命令行、Docker 容器）中也能正常使用 Java AWT 绘制图片。
 *
 * <h2>字符集说明</h2>
 * 预定义字符串 {@code CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"}，
 * 已剔除数字 0（与字母 O 相似）、数字 1（与字母 I 相似）等易混淆字符，
 * 提升用户体验的同时保持安全性。
 *
 * @author blog-team
 * @see    LoginServlet   登录时校验验证码
 * @see    RegisterServlet 注册时校验验证码
 */
@WebServlet("/captcha")
public class CaptchaServlet extends HttpServlet {

    /** 验证码图片宽度（像素） */
    private static final int WIDTH = 120;
    /** 验证码图片高度（像素） */
    private static final int HEIGHT = 44;
    /** 随机数生成器（全局复用，避免频繁创建） */
    private static final Random RANDOM = new Random();
    /**
     * 验证码候选字符集。
     * 排除了 0/O/1/I 等易混淆字符，确保用户能清晰辨认。
     */
    private static final String CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

    /**
     * 静态初始化块：启用 AWT 无头模式（Headless Mode）。
     * 必须设置，否则在无图形界面的 Linux 服务器 / Docker 容器中运行时会抛出
     * {@link java.awt.HeadlessException} 异常，导致验证码无法生成。
     */
    static {
        System.setProperty("java.awt.headless", "true");
    }

    /**
     * 处理 GET 请求：生成验证码图片并返回给客户端。
     *
     * <p>当用户在浏览器中访问 {@code /captcha}，或在登录页面的
     * {@code <img src="captcha">} 标签加载时触发此方法。</p>
     *
     * <p>该方法为 doGet 而非 doPost，因为验证码图片通常通过
     * {@code <img>} 标签的 GET 请求加载，无需表单 POST 提交。</p>
     *
     * @param request  HTTP 请求对象，用于获取当前 Session
     * @param response HTTP 响应对象，用于输出 PNG 图片流
     * @throws ServletException Servlet 异常
     * @throws IOException      输出流写入异常
     */
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        // ========== 第 1 步：随机生成 4 位验证码字符 ==========
        // 每次循环从 CHARS 字符集中随机取一个字符，拼成 4 位字符串
        StringBuilder captchaText = new StringBuilder();
        for (int i = 0; i < 4; i++) {
            captchaText.append(CHARS.charAt(RANDOM.nextInt(CHARS.length())));
        }

        // ========== 第 2 步：将验证码原文存入 Session ==========
        // 后续 LoginServlet 会从 Session 中取出验证码原文与用户输入进行比对
        HttpSession session = request.getSession();
        session.setAttribute("captcha", captchaText.toString());

        // 打印日志，方便开发调试时查看生成的验证码内容
        System.out.println("生成验证码: " + captchaText + ", SessionID: " + session.getId());

        // ========== 第 3 步：创建空白画布（RGB 色彩模式） ==========
        // TYPE_INT_RGB 表示不包含 alpha 透明度通道，减小图片体积
        BufferedImage image = new BufferedImage(WIDTH, HEIGHT, BufferedImage.TYPE_INT_RGB);
        Graphics2D g = image.createGraphics();

        // ========== 第 4 步：绘制浅灰背景 ==========
        // 使用接近白色的浅灰背景，避免纯白刺眼
        g.setColor(new Color(248, 248, 248));
        g.fillRect(0, 0, WIDTH, HEIGHT);

        // ========== 第 5 步：绘制灰色边框 ==========
        // 让验证码区域与页面其他元素有视觉分隔
        g.setColor(new Color(220, 220, 220));
        g.drawRect(0, 0, WIDTH - 1, HEIGHT - 1);

        // ========== 第 6 步：设置字体 ==========
        // Arial 加粗 26 号，清晰易读，同时 TTF 字体增加了 OCR 识别难度
        g.setFont(new Font("Arial", Font.BOLD, 26));

        // ========== 第 7 步：逐个绘制 4 个验证码字符 ==========
        // 每个字符使用随机颜色（偏蓝色调 RGB 范围），并随机微调纵向位置
        // 这样生成的字符颜色和位置都不一样，加大机器识别难度
        for (int i = 0; i < 4; i++) {
            // 随机生成该字符的颜色（R: 40~120, G: 80~180, B: 180~255，偏蓝紫色调）
            int r = 40 + RANDOM.nextInt(80);
            int gr = 80 + RANDOM.nextInt(100);
            int b = 180 + RANDOM.nextInt(75);
            g.setColor(new Color(r, gr, b));
            // 水平位置：从像素 18 开始，每个字符间隔 24 像素
            int x = 18 + i * 24;
            // 垂直位置：基线在像素 30，随机上下偏移 ±3 像素，让字符不严格对齐
            int y = 30 + (RANDOM.nextInt(6) - 3);
            // 将该字符绘制到画布上
            g.drawString(String.valueOf(captchaText.charAt(i)), x, y);
        }

        // ========== 第 8 步：绘制干扰线（噪声） ==========
        // 在图片上画 4 条随机位置的浅灰色线段，进一步增加 OCR 识别难度
        g.setColor(new Color(180, 180, 180));
        for (int i = 0; i < 4; i++) {
            // 起点和终点坐标均为随机值，覆盖整个画布
            int x1 = RANDOM.nextInt(WIDTH);
            int y1 = RANDOM.nextInt(HEIGHT);
            int x2 = RANDOM.nextInt(WIDTH);
            int y2 = RANDOM.nextInt(HEIGHT);
            g.drawLine(x1, y1, x2, y2);
        }

        // ========== 第 9 步：释放图形上下文资源 ==========
        // 调用 dispose() 释放 Graphics2D 持有的系统资源（字体、颜色等）
        g.dispose();

        // ========== 第 10 步：设置 HTTP 响应头，禁止浏览器缓存 ==========
        // 验证码每次都应该不同，如果被浏览器缓存会导致用户看到旧的验证码图片
        response.setContentType("image/png");
        // HTTP 1.1 缓存控制：禁止一切缓存行为
        response.setHeader("Cache-Control", "no-store, no-cache, must-revalidate, max-age=0");
        // HTTP 1.0 兼容：禁止缓存
        response.setHeader("Pragma", "no-cache");
        // 设置过期时间为 0，确保代理服务器也不缓存
        response.setDateHeader("Expires", 0);

        // ========== 第 11 步：将图片写入 HTTP 响应输出流 ==========
        // 使用 try-with-resources 确保输出流自动关闭
        try (OutputStream os = response.getOutputStream()) {
            // ImageIO.write 将 BufferedImage 编码为 PNG 格式并写入流
            ImageIO.write(image, "PNG", os);
            // 强制刷新输出流，确保所有字节都被发送到客户端
            os.flush();
        }
    }

}