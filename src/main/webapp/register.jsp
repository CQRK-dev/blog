<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>注册 — Blog</title>
    <style>
        /* ========== 全局配色变量，和登录页保持一致 ========== */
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

        * { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family:var(--font);
            background:var(--bg);
            color:var(--text);
            min-height:100vh;
            display:flex; align-items:center; justify-content:center;
            padding:20px;
            -webkit-font-smoothing:antialiased;
            overflow:hidden;
        }

        /* ========== 背景装饰 ========== */
        .bg-grid {
            position:fixed; inset:0; pointer-events:none; z-index:0;
            opacity:0.22;
            background-image:radial-gradient(rgba(255,255,255,0.04) 1px, transparent 1px);
            background-size:34px 34px;
        }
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

        /* ========== 卡片容器 ========== */
        .register-box {
            position:relative; z-index:1;
            background:rgba(13,11,27,0.88);
            backdrop-filter:blur(40px) saturate(180%);
            border:1px solid rgba(255,255,255,0.07);
            border-radius:var(--radius);
            padding:44px 40px;
            width:100%; max-width:420px;
            box-shadow:0 24px 80px rgba(0,0,0,0.55), 0 0 0 1px rgba(255,255,255,0.03);
        }
        /* 顶部发光线条 */
        .register-box::before {
            content:'';
            position:absolute; top:-1px; left:50%; transform:translateX(-50%);
            width:70%; height:1px;
            background:linear-gradient(90deg, transparent, rgba(124,111,240,0.35), transparent);
        }

        /* ========== Logo区域 ========== */
        .logo { text-align:center; margin-bottom:28px; }
        .logo .logo-icon {
            width:48px; height:48px; border-radius:13px;
            background:linear-gradient(135deg, var(--primary), #9B8FF0);
            display:flex; align-items:center; justify-content:center;
            color:#fff; font-size:22px; font-weight:800;
            margin:0 auto 12px;
        }
        .logo h1 {
            font-size:26px; font-weight:750; letter-spacing:-0.5px;
            background:linear-gradient(135deg, #A78BFA, var(--accent));
            -webkit-background-clip:text;
            -webkit-text-fill-color:transparent;
        }
        .logo p {
            font-size:13px; color:var(--text-secondary); margin-top:4px;
        }

        /* ========== 提示消息 ========== */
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

        /* ========== 表单控件 ========== */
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

        /* ========== 注册按钮 ========== */
        .btn-register {
            width:100%; padding:12px;
            background:linear-gradient(135deg, var(--primary), #9B8FF0);
            color:#fff; border:none;
            border-radius:var(--radius-xs);
            font-size:14px; font-weight:650;
            cursor:pointer;
            transition:var(--transition);
            margin-top:6px;
            font-family:var(--font);
            letter-spacing:0.2px;
        }
        .btn-register:hover {
            box-shadow:0 6px 24px rgba(124,111,240,0.35);
            transform:translateY(-1px);
        }
        .btn-register:active { transform:translateY(0); }

        /* ========== 底部链接 ========== */
        .bottom-links {
            margin-top:20px; text-align:center;
            display:flex; flex-direction:column; gap:8px;
        }
        .bottom-links .divider-text {
            font-size:11.5px; color:var(--text-muted);
            display:flex; align-items:center; gap:12px;
        }
        .bottom-links .divider-text::before,
        .bottom-links .divider-text::after {
            content:''; flex:1; height:1px;
            background:var(--border);
        }
        .btn-back {
            display:inline-flex; align-items:center; justify-content:center; gap:5px;
            padding:10px 14px;
            border-radius:var(--radius-xs);
            color:var(--text-secondary); text-decoration:none;
            font-size:13.5px; font-weight:500;
            transition:var(--transition);
            background:rgba(255,255,255,0.02);
            border:1.5px solid var(--border);
        }
        .btn-back:hover {
            color:var(--primary);
            border-color:rgba(124,111,240,0.25);
            background:rgba(124,111,240,0.04);
        }

        /* ========== 响应式 ========== */
        @media (max-width:500px) {
            .register-box { padding:32px 24px; }
            .logo h1 { font-size:22px; }
        }
    </style>
</head>
<body>

<%-- 背景装饰 --%>
<div class="bg-grid"></div>
<div class="bg-orbs"></div>

<%-- 注册卡片 --%>
<div class="register-box">
    <div class="logo">
        <div class="logo-icon">B</div>
        <h1>Blog</h1>
        <p>创建一个新账号，开始你的创作之旅</p>
    </div>

    <%-- 错误提示 --%>
    <c:if test="${not empty error}">
        <div class="alert alert-error">
            <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>
            ${error}
        </div>
    </c:if>

    <%-- 注册表单 --%>
    <form action="${pageContext.request.contextPath}/register" method="post" autocomplete="off">
        <%-- 用户名 --%>
        <div class="form-group">
            <label>用户名</label>
            <input type="text" name="username" placeholder="请输入用户名"
                   value="${requestScope.username}" required autocomplete="off">
        </div>

        <%-- 密码 --%>
        <div class="form-group">
            <label>密码</label>
            <input type="password" name="password" placeholder="请输入密码（至少6位）"
                   required autocomplete="off" minlength="6">
        </div>

        <%-- 确认密码 --%>
        <div class="form-group">
            <label>确认密码</label>
            <input type="password" name="confirmPassword" placeholder="请再次输入密码"
                   required autocomplete="off" minlength="6">
        </div>

        <button type="submit" class="btn-register">注 册</button>
    </form>

    <div class="bottom-links">
        <span class="divider-text">已有账号？</span>
        <a href="${pageContext.request.contextPath}/login.jsp" class="btn-back">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
            返回登录
        </a>
    </div>
</div>

</body>
</html>
