<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>登录 — Blog</title>
    <style>
        /* ========== 全局配色变量，方便统一修改 ========== */
        :root {
            --bg: #06050F;
            --surface: #0D0B1B;
            --card: rgba(255,255,255,0.025);
            --text: #EDECF2;
            --text-secondary: #9898B0;
            --text-muted: #5E5E78;
            --primary: #7C6FF0;
            --primary-glow: rgba(124,111,240,0.3);
            --accent: #F062A0;
            --green: #3DD6A6;
            --red: #F5526E;
            --border: rgba(255,255,255,0.06);
            --radius: 18px;
            --radius-sm: 13px;
            --radius-xs: 9px;
            --transition: 0.22s cubic-bezier(0.16,1,0.3,1);
            --font: 'Inter','SF Pro Display','PingFang SC','Microsoft YaHei',system-ui,-apple-system,sans-serif;
        }

        /* ========== 全局重置，消除浏览器默认样式差异 ========== */
        * { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family:var(--font);
            background:var(--bg);
            color:var(--text);
            min-height:100vh;
            display:flex;
            align-items:center;
            justify-content:center;
            -webkit-font-smoothing:antialiased;
            overflow:hidden;
        }

        /* ========== 背景装饰层：网格点阵，增加科技感 ========== */
        .bg-grid {
            position:fixed; inset:0; pointer-events:none; z-index:0;
            opacity:0.22;
            background-image:radial-gradient(rgba(255,255,255,0.04) 1px, transparent 1px);
            background-size:34px 34px;
        }

        /* ========== 背景光晕动画 ========== */
        .bg-orbs { position:fixed; inset:0; pointer-events:none; z-index:0; }
        .bg-orbs::before {
            content:'';
            position:absolute;
            width:750px; height:750px;
            background:radial-gradient(circle, rgba(124,111,240,0.1) 0%, transparent 70%);
            top:-280px; left:-180px; border-radius:50%;
            animation:orbFloat1 18s ease-in-out infinite;
        }
        .bg-orbs::after {
            content:'';
            position:absolute;
            width:550px; height:550px;
            background:radial-gradient(circle, rgba(240,98,160,0.07) 0%, transparent 70%);
            bottom:-200px; right:-130px; border-radius:50%;
            animation:orbFloat2 22s ease-in-out infinite;
        }
        @keyframes orbFloat1 {
            0%,100% { transform:translate(0,0) rotate(0deg); }
            50% { transform:translate(40px,25px) rotate(4deg); }
        }
        @keyframes orbFloat2 {
            0%,100% { transform:translate(0,0) rotate(0deg); }
            50% { transform:translate(-30px,35px) rotate(-4deg); }
        }

        /* ========== 主容器：左右两栏布局 ========== */
        .login-container {
            position:relative; z-index:1;
            display:flex;
            width:920px;
            max-width:96vw;
            min-height:560px;
            background:rgba(13,11,27,0.88);
            backdrop-filter:blur(40px) saturate(180%);
            border:1px solid rgba(255,255,255,0.07);
            border-radius:var(--radius);
            box-shadow:0 24px 80px rgba(0,0,0,0.55), 0 0 0 1px rgba(255,255,255,0.03);
            overflow:hidden;
        }

        /* ========== 左侧：宣传展示区 ========== */
        .login-left {
            flex:1;
            padding:48px 44px;
            display:flex;
            flex-direction:column;
            justify-content:center;
            background:linear-gradient(160deg, rgba(124,111,240,0.06) 0%, rgba(13,11,27,0.5) 50%, rgba(240,98,160,0.04) 100%);
            border-right:1px solid rgba(255,255,255,0.05);
            position:relative;
            overflow:hidden;
        }
        /* 左侧装饰线条 */
        .login-left::before {
            content:'';
            position:absolute;
            top:30px; left:30px; right:30px; bottom:30px;
            border:1px solid rgba(124,111,240,0.08);
            border-radius:12px;
            pointer-events:none;
        }
        /* 左侧角落光点 */
        .corner-dot {
            position:absolute;
            width:8px; height:8px;
            border-radius:50%;
            background:var(--primary);
            box-shadow:0 0 16px var(--primary-glow);
        }
        .corner-dot.tl { top:36px; left:36px; }
        .corner-dot.tr { top:36px; right:36px; }
        .corner-dot.bl { bottom:36px; left:36px; }
        .corner-dot.br { bottom:36px; right:36px; }

        .brand-logo {
            display:flex; align-items:center; gap:10px; margin-bottom:10px;
        }
        .brand-logo .logo-icon {
            width:44px; height:44px;
            border-radius:11px;
            background:linear-gradient(135deg, var(--primary), #9B8FF0);
            display:flex; align-items:center; justify-content:center;
            color:#fff; font-size:20px; font-weight:800;
        }
        .brand-logo .logo-text {
            font-size:26px; font-weight:750; letter-spacing:-0.5px;
            background:linear-gradient(135deg, #A78BFA, var(--accent));
            -webkit-background-clip:text;
            -webkit-text-fill-color:transparent;
        }

        .left-title {
            font-size:26px; font-weight:750; margin:18px 0 8px;
            letter-spacing:-0.4px; line-height:1.3;
        }
        .left-title .highlight {
            background:linear-gradient(135deg, var(--primary), #A78BFA);
            -webkit-background-clip:text;
            -webkit-text-fill-color:transparent;
        }
        .left-desc {
            font-size:14px; color:var(--text-secondary); line-height:1.7; margin-bottom:28px;
        }

        /* 特性列表 */
        .feature-list {
            list-style:none;
            display:flex; flex-direction:column; gap:14px;
        }
        .feature-list li {
            display:flex; align-items:center; gap:12px;
            font-size:13.5px; color:var(--text-secondary);
            padding:10px 14px;
            border-radius:9px;
            background:rgba(255,255,255,0.02);
            border:1px solid rgba(255,255,255,0.03);
            transition:all 0.25s ease;
        }
        .feature-list li:hover {
            background:rgba(124,111,240,0.06);
            border-color:rgba(124,111,240,0.12);
            color:var(--text);
            transform:translateX(4px);
        }
        .feature-dot {
            width:30px; height:30px; border-radius:8px;
            display:flex; align-items:center; justify-content:center;
            font-size:14px; flex-shrink:0;
        }
        .feature-dot.f1 { background:rgba(124,111,240,0.12); color:var(--primary); }
        .feature-dot.f2 { background:rgba(61,214,166,0.12); color:var(--green); }
        .feature-dot.f3 { background:rgba(245,200,66,0.12); color:#F5C842; }

        /* ========== 右侧：登录表单区 ========== */
        .login-right {
            width:420px;
            padding:48px 40px;
            display:flex;
            flex-direction:column;
            justify-content:center;
        }
        .login-right .section-title {
            font-size:24px; font-weight:750; margin-bottom:4px;
            letter-spacing:-0.3px;
        }
        .login-right .section-sub {
            font-size:13px; color:var(--text-muted); margin-bottom:28px;
        }

        /* 提示消息 */
        .alert {
            padding:11px 14px; border-radius:var(--radius-xs);
            font-size:12.5px; margin-bottom:16px;
            display:flex; align-items:center; gap:7px;
        }
        .alert-error {
            background:rgba(245,82,110,0.08);
            color:var(--red);
            border:1px solid rgba(245,82,110,0.15);
        }
        .alert-success {
            background:rgba(61,214,166,0.08);
            color:var(--green);
            border:1px solid rgba(61,214,166,0.15);
        }

        /* 表单控件 */
        .form-group { margin-bottom:15px; }
        .form-group label {
            display:block; font-size:12.5px; font-weight:600;
            color:var(--text-secondary); margin-bottom:5px; letter-spacing:0.2px;
        }
        .form-group input {
            width:100%; padding:11px 14px;
            border:1.5px solid var(--border);
            border-radius:var(--radius-xs);
            font-size:13.5px; outline:none;
            transition:var(--transition);
            background:rgba(255,255,255,0.03);
            color:var(--text); font-family:var(--font);
        }
        .form-group input:focus {
            border-color:rgba(124,111,240,0.4);
            box-shadow:0 0 0 3px rgba(124,111,240,0.08);
        }
        .form-group input::placeholder { color:var(--text-muted); }

        /* 验证码行：输入框 + 图片并排 */
        .captcha-row {
            display:flex; gap:10px; align-items:center;
        }
        .captcha-row input {
            flex:1;
        }
        /* 验证码输入框包装：用于放置眼睛按钮 */
        .captcha-input-wrap {
            flex:1; position:relative; display:flex; align-items:center;
        }
        .captcha-input-wrap input {
            width:100%; padding-right:38px;
        }
        /* 验证码眼睛按钮：点击切换显示/隐藏 */
        .captcha-eye {
            position:absolute; right:6px; top:50%; transform:translateY(-50%);
            background:none; border:none; cursor:pointer; padding:3px;
            color:var(--text-muted); display:flex; align-items:center; justify-content:center;
            transition:color 0.2s; border-radius:4px;
        }
        .captcha-eye:hover { color:var(--text); }
        .captcha-eye.show { color:var(--primary); }
        .captcha-img {
            width:110px; height:38px;
            border-radius:var(--radius-xs);
            border:1px solid var(--border);
            cursor:pointer;
            transition:all 0.2s ease;
            background:rgba(255,255,255,0.03);
        }
        .captcha-img:hover {
            border-color:rgba(124,111,240,0.4);
            box-shadow:0 0 0 2px rgba(124,111,240,0.08);
        }
        .captcha-tip {
            font-size:11px; color:var(--text-muted); margin-top:3px;
        }

        /* 登录按钮 */
        .btn-login {
            width:100%; padding:12px;
            background:var(--primary);
            color:#fff; border:none;
            border-radius:var(--radius-xs);
            font-size:14px; font-weight:650;
            cursor:pointer;
            transition:var(--transition);
            margin-top:6px;
            font-family:var(--font);
            letter-spacing:0.2px;
            position:relative;
            overflow:hidden;
        }
        .btn-login:hover {
            background:#8B7DF5;
            box-shadow:0 6px 24px rgba(124,111,240,0.35);
            transform:translateY(-1px);
        }
        .btn-login:active { transform:translateY(0); }

        /* 底部链接 */
        .bottom-links {
            margin-top:20px; text-align:center;
            display:flex; flex-direction:column; gap:8px;
        }
        .bottom-links a {
            color:var(--text-muted); text-decoration:none;
            font-size:13px; font-weight:500;
            transition:var(--transition);
        }
        .bottom-links a:hover { color:var(--primary); }
        .bottom-links .divider-text {
            font-size:11.5px; color:var(--text-muted);
            display:flex; align-items:center; gap:12px;
        }
        .bottom-links .divider-text::before,
        .bottom-links .divider-text::after {
            content:''; flex:1; height:1px;
            background:var(--border);
        }

        /* 按钮：回首页 */
        .btn-home {
            display:inline-flex; align-items:center; gap:5px;
            padding:7px 14px;
            border-radius:7px;
            color:var(--text-muted); text-decoration:none;
            font-size:12.5px; font-weight:500;
            transition:var(--transition);
            background:rgba(255,255,255,0.02);
            border:1px solid var(--border);
        }
        .btn-home:hover {
            color:var(--text);
            background:rgba(255,255,255,0.05);
        }

        /* ========== 响应式：小屏幕时左右变上下 ========== */
        @media (max-width:768px) {
            .login-container {
                flex-direction:column;
                width:100%;
                max-width:420px;
                min-height:auto;
            }
            .login-left {
                padding:32px 28px;
                border-right:none;
                border-bottom:1px solid rgba(255,255,255,0.05);
            }
            .login-left::before { display:none; }
            .corner-dot { display:none; }
            .left-title { font-size:22px; }
            .login-right {
                width:100%;
                padding:32px 28px;
            }
            .feature-list { gap:8px; }
            .feature-list li { padding:8px 10px; font-size:12px; }
        }
    </style>
</head>
<body>

<%-- 背景装饰 --%>
<div class="bg-grid"></div>
<div class="bg-orbs"></div>

<%-- 主容器：左右两栏 --%>
<div class="login-container">

    <%-- ========== 左侧：宣传展示区 ========== --%>
    <div class="login-left">
        <div class="corner-dot tl"></div>
        <div class="corner-dot tr"></div>
        <div class="corner-dot bl"></div>
        <div class="corner-dot br"></div>

        <div class="brand-logo">
            <div class="logo-icon">B</div>
            <span class="logo-text">Blog</span>
        </div>

        <h2 class="left-title">
            记录思考，<br><span class="highlight">分享知识</span>
        </h2>
        <p class="left-desc">
            一个简洁、优雅的写作平台。让每一个想法都有回响，让每一篇文章都找到读者。
        </p>

        <%-- 三个核心特色 --%>
        <ul class="feature-list">
            <li>
                <div class="feature-dot f1">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
                </div>
                轻松创作，Markdown 编辑器随心写
            </li>
            <li>
                <div class="feature-dot f2">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>
                </div>
                收藏与点赞，不错过任何好内容
            </li>
            <li>
                <div class="feature-dot f3">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/></svg>
                </div>
                社区互动，与志同道合的人交流
            </li>
        </ul>
    </div>

    <%-- ========== 右侧：登录表单区 ========== --%>
    <div class="login-right">
        <h3 class="section-title">欢迎回来</h3>
        <p class="section-sub">登录你的账号，继续创作之旅</p>

        <%-- 错误提示 --%>
        <c:if test="${not empty error}">
            <div class="alert alert-error">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
                ${error}
            </div>
        </c:if>

        <%-- 成功提示（注册成功后跳转过来时显示） --%>
        <c:if test="${not empty success}">
            <div class="alert alert-success">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/><polyline points="22 4 12 14.01 9 11.01"/></svg>
                ${success}
            </div>
        </c:if>

        <%-- 登录表单，提交到 /login --%>
        <form action="${pageContext.request.contextPath}/login" method="post" autocomplete="off">
            <%-- 用户名 --%>
            <div class="form-group">
                <label>用户名</label>
                <input type="text" name="username" placeholder="请输入用户名"
                       value="${requestScope.username}" required autocomplete="off">
            </div>

            <%-- 密码 --%>
            <div class="form-group">
                <label>密码</label>
                <input type="password" name="password" placeholder="请输入密码" required autocomplete="off">
            </div>

            <%-- 验证码：输入框 + 图片并排，点击图片可刷新 --%>
            <div class="form-group">
                <label>验证码</label>
                <div class="captcha-row">
                    <div class="captcha-input-wrap">
                        <input type="password" name="captcha" placeholder="输入验证码"
                               maxlength="4" required autocomplete="off"
                               id="captchaInput"
                               style="text-transform:uppercase;letter-spacing:3px;font-weight:600;font-size:15px;">
                        <button type="button" class="captcha-eye" id="captchaEye"
                                onclick="toggleCaptchaVisibility()"
                                title="点击显示验证码">
                            <%-- 眼睛关闭图标（验证码隐藏时显示） --%>
                            <svg id="captchaEyeOff" width="18" height="18" viewBox="0 0 24 24"
                                 fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                                <path d="M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94"/>
                                <path d="M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19"/>
                                <path d="M14.12 14.12a3 3 0 1 1-4.24-4.24"/>
                                <line x1="1" y1="1" x2="23" y2="23"/>
                            </svg>
                            <%-- 眼睛睁开图标（验证码显示时显示） --%>
                            <svg id="captchaEyeOn" width="18" height="18" viewBox="0 0 24 24"
                                 fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"
                                 style="display:none;">
                                <path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/>
                                <circle cx="12" cy="12" r="3"/>
                            </svg>
                        </button>
                    </div>
                    <img src="${pageContext.request.contextPath}/captcha?t=<%= System.currentTimeMillis() %>"
                         class="captcha-img"
                         alt="验证码"
                         title="看不清？点击换一张"
                         id="captchaImg"
                         onclick="refreshCaptcha()">
                </div>
                <p class="captcha-tip">点击右侧图片刷新验证码 | 点击眼睛图标查看输入</p>
            </div>

            <button type="submit" class="btn-login">登 录</button>
        </form>

        <div class="bottom-links">
            <a href="${pageContext.request.contextPath}/register.jsp">还没有账号？立即注册</a>
            <span class="divider-text">或</span>
            <a href="${pageContext.request.contextPath}/index" class="btn-home" style="justify-content:center;">
                <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V9z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>
                返回首页
            </a>
        </div>
    </div>
</div>

<script>
    /*
     * 切换验证码输入框的显示/隐藏
     * 默认是密码模式（隐藏），点击眼睛图标切换到文本模式（显示）
     * 眼睛图标也会在"闭眼"和"睁眼"两个 SVG 之间切换
     */
    function toggleCaptchaVisibility() {
        var input = document.getElementById('captchaInput');
        var eyeBtn = document.getElementById('captchaEye');
        var eyeOff = document.getElementById('captchaEyeOff');
        var eyeOn = document.getElementById('captchaEyeOn');
        if (input.type === 'password') {
            input.type = 'text';
            eyeBtn.classList.add('show');
            eyeOff.style.display = 'none';
            eyeOn.style.display = 'block';
            eyeBtn.title = '点击隐藏验证码';
        } else {
            input.type = 'password';
            eyeBtn.classList.remove('show');
            eyeOff.style.display = 'block';
            eyeOn.style.display = 'none';
            eyeBtn.title = '点击显示验证码';
        }
    }

    /*
     * 刷新验证码图片
     * 给URL后面拼一个随机时间戳，这样浏览器就不会用缓存的老图片了
     * 刷新后自动隐藏验证码输入内容并清空输入框
     */
    function refreshCaptcha() {
        var img = document.getElementById('captchaImg');
        img.src = '${pageContext.request.contextPath}/captcha?t=' + Date.now();
        // 刷新后自动清空输入框，方便重新输入
        var input = document.getElementById('captchaInput');
        if (input) {
            input.value = '';
            // 刷新验证码后恢复为密码模式（隐藏输入）
            if (input.type === 'text') {
                toggleCaptchaVisibility();
            }
        }
        // 自动聚焦到验证码输入框
        if (input) input.focus();
    }

    /*
     * 页面加载完成后，如果之前有错误提示（说明验证码可能已经被消耗了），
     * 自动刷新一下验证码图片，确保用户看到的是新验证码。
     *
     * 注意：此处不再自动刷新。
     * <img> 标签的 src 已带上服务器时间戳（t=...），浏览器不会使用缓存的老图片，
     * 每次页面渲染都会请求一张全新的验证码。之前的自动刷新逻辑会导致浏览器在极
     * 短时间内连续请求两次 /captcha，两次请求到达服务器的先后顺序不可控，可能
     * 出现 session 存的是第二次请求的验证码，但浏览器显示的是第一次请求的图片，
     * 造成"验证码和图片不一致"的 bug。
     */
</script>

</body>
</html>
