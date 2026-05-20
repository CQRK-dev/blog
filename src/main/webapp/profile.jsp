<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人中心 — Blog</title>
    <style>
        :root {
            --bg: #06050C;
            --surface: #0C0A18;
            --surface-raised: #100D22;
            --card: rgba(255,255,255,0.025);
            --card-hover: rgba(255,255,255,0.05);
            --text: #F0EDF6;
            --text-secondary: #9D9AB8;
            --text-muted: #5C5A72;
            --border: rgba(255,255,255,0.05);
            --border-strong: rgba(255,255,255,0.10);
            --primary: #7B5CE7;
            --primary-glow: rgba(123,92,231,0.18);
            --accent: #D4A853;
            --accent-glow: rgba(212,168,83,0.12);
            --rose: #F0628E;
            --rose-glow: rgba(240,98,142,0.12);
            --teal: #2DD4BF;
            --teal-glow: rgba(45,212,191,0.12);
            --amber: #F59E0B;
            --amber-glow: rgba(245,158,11,0.12);
            --radius: 20px;
            --radius-sm: 14px;
            --radius-xs: 10px;
            --ease: cubic-bezier(0.16, 1, 0.3, 1);
            --font: 'Inter', 'SF Pro Display', 'PingFang SC', 'Microsoft YaHei', system-ui, -apple-system, sans-serif;
        }
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:var(--font); background:var(--bg); color:var(--text); min-height:100vh; -webkit-font-smoothing:antialiased; }

        /* Ambient */
        .bg-scene { position:fixed; inset:0; pointer-events:none; z-index:0; }
        .bg-scene::before { content:''; position:absolute; width:900px; height:900px; background:radial-gradient(circle, rgba(123,92,231,0.06) 0%, transparent 70%); top:-350px; right:-250px; border-radius:50%; }
        .bg-scene::after { content:''; position:absolute; width:600px; height:600px; background:radial-gradient(circle, rgba(212,168,83,0.04) 0%, transparent 70%); bottom:-200px; left:-150px; border-radius:50%; }
        .bg-dots { position:fixed; inset:0; pointer-events:none; z-index:0; opacity:0.03; background-image:radial-gradient(rgba(255,255,255,0.3) 1px, transparent 1px); background-size:32px 32px; }

        /* Navbar */
        .navbar { position:sticky; top:0; z-index:100; background:rgba(6,5,12,0.82); backdrop-filter:blur(28px) saturate(180%); border-bottom:1px solid transparent; background-image:linear-gradient(rgba(6,5,12,0.82),rgba(6,5,12,0.82)),linear-gradient(90deg,rgba(123,92,231,0.15),rgba(212,168,83,0.08),rgba(123,92,231,0.15)); background-origin:border-box; background-clip:padding-box,border-box; padding:0 24px; }
        .navbar-inner { max-width:1200px; margin:0 auto; display:flex; align-items:center; height:62px; gap:6px; }
        .nav-brand { font-size:18px; font-weight:750; letter-spacing:-0.3px; background:linear-gradient(135deg, #A78BFA, #D4A853); -webkit-background-clip:text; -webkit-text-fill-color:transparent; text-decoration:none; margin-right:auto; }
        .nav-link { padding:7px 16px; border-radius:10px; color:var(--text-secondary); text-decoration:none; font-size:13px; font-weight:530; transition:all 0.2s ease; }
        .nav-link:hover { color:var(--text); background:rgba(255,255,255,0.06); }
        .nav-link.active { color:#fff; background:rgba(123,92,231,0.15); }
        .btn-publish { padding:7px 18px; border-radius:10px; background:linear-gradient(135deg, var(--primary), #9B7CF0); color:#fff; text-decoration:none; font-size:13px; font-weight:600; transition:all 0.25s ease; }
        .btn-publish:hover { transform:translateY(-1px); box-shadow:0 4px 20px var(--primary-glow); }
        .nav-dropdown { position:relative; display:inline-flex; align-items:center; }
        .nav-dropdown-btn { padding:3px; border-radius:50%; cursor:pointer; background:none; border:none; transition:all 0.2s ease; }
        .nav-dropdown-btn:hover { box-shadow:0 0 0 3px rgba(123,92,231,0.25); }
        .nav-dropdown-content { position:absolute; top:calc(100% + 10px); right:0; min-width:220px; background:rgba(16,13,34,0.96); backdrop-filter:blur(40px); border:1px solid rgba(255,255,255,0.08); border-radius:14px; box-shadow:0 20px 60px rgba(0,0,0,0.5); opacity:0; visibility:hidden; transform:translateY(-8px) scale(0.96); transition:all 0.22s var(--ease); z-index:101; padding:6px; }
        .nav-dropdown:hover .nav-dropdown-content, .nav-dropdown:focus-within .nav-dropdown-content { opacity:1; visibility:visible; transform:translateY(0) scale(1); }
        .nav-dropdown-item { display:flex; align-items:center; gap:10px; padding:10px 14px; border-radius:8px; color:var(--text-secondary); text-decoration:none; font-size:13px; transition:all 0.15s ease; }
        .nav-dropdown-item:hover { background:rgba(255,255,255,0.06); color:var(--text); }
        .nav-dropdown-divider { height:1px; background:rgba(255,255,255,0.06); margin:6px 0; }
        .user-avatar-xs { width:33px; height:33px; border-radius:50%; border:2px solid rgba(167,139,250,0.5); object-fit:cover; }
        .user-avatar-placeholder-xs { width:33px; height:33px; border-radius:50%; background:linear-gradient(135deg, var(--primary), #9B7CF0); display:flex; align-items:center; justify-content:center; color:#fff; font-size:14px; font-weight:700; }

        /* Alerts */
        .alert { padding:13px 18px; border-radius:var(--radius-xs); font-size:13.5px; margin-bottom:28px; display:flex; align-items:center; gap:8px; animation:slideDown 0.3s ease; }
        @keyframes slideDown { from { opacity:0; transform:translateY(-8px); } to { opacity:1; transform:translateY(0); } }
        .alert-error { background:rgba(240,98,142,0.08); color:#F0628E; border:1px solid rgba(240,98,142,0.15); }
        .alert-success { background:rgba(45,212,191,0.08); color:var(--teal); border:1px solid rgba(45,212,191,0.15); }

        /* ========== MAIN LAYOUT ========== */
        .page-wrap { max-width:1060px; margin:0 auto; padding:0 24px 60px; position:relative; z-index:1; }

        /* Hero banner */
        .hero { margin-top:32px; border-radius:var(--radius); background:linear-gradient(160deg, rgba(123,92,231,0.08) 0%, rgba(16,13,34,0.6) 40%, rgba(212,168,83,0.04) 100%); border:1px solid var(--border); position:relative; overflow:hidden; padding:44px 40px 36px; }
        .hero::before { content:''; position:absolute; top:0; left:0; right:0; height:1px; background:linear-gradient(90deg, transparent, rgba(123,92,231,0.3), rgba(212,168,83,0.2), transparent); }
        .hero-inner { display:flex; align-items:center; gap:36px; position:relative; z-index:1; }

        /* Avatar */
        .avatar-block { flex-shrink:0; position:relative; }
        .avatar-outer-ring { width:150px; height:150px; border-radius:50%; padding:4px; background:linear-gradient(145deg, var(--primary), var(--accent), var(--primary)); position:relative; }
        .avatar-outer-ring::after { content:''; position:absolute; inset:-12px; border-radius:50%; border:1px solid rgba(123,92,231,0.12); animation:avatarPulse 3s ease-in-out infinite; }
        @keyframes avatarPulse { 0%,100% { transform:scale(1); opacity:0.4; } 50% { transform:scale(1.04); opacity:1; } }
        .avatar-inner { width:100%; height:100%; border-radius:50%; overflow:hidden; background:var(--surface); display:flex; align-items:center; justify-content:center; position:relative; }
        .avatar-inner img { width:100%; height:100%; object-fit:cover; }
        .avatar-inner .avatar-ph { font-size:60px; color:#7B5CE7; opacity:0.5; }
        .avatar-hover { position:absolute; inset:0; border-radius:50%; background:rgba(0,0,0,0.5); display:flex; align-items:center; justify-content:center; opacity:0; transition:all 0.25s ease; cursor:pointer; }
        .avatar-inner:hover .avatar-hover { opacity:1; }
        .avatar-hover span { font-size:13px; font-weight:600; color:#fff; }

        /* User info in hero */
        .user-summary { flex:1; min-width:0; }
        .user-name-row { display:flex; align-items:center; gap:12px; margin-bottom:6px; flex-wrap:wrap; }
        .user-name { font-size:28px; font-weight:750; letter-spacing:-0.5px; }
        .user-handle { font-size:14px; color:var(--text-muted); margin-bottom:10px; }
        .role-tag { display:inline-block; padding:4px 12px; border-radius:14px; font-size:11px; font-weight:650; letter-spacing:0.3px; }
        .role-super { background:rgba(240,98,142,0.12); color:#F0628E; }
        .role-admin { background:rgba(212,168,83,0.12); color:var(--accent); }
        .role-user { background:rgba(123,92,231,0.12); color:#A78BFA; }
        .user-meta-row { display:flex; gap:20px; margin-top:14px; flex-wrap:wrap; }
        .user-meta-item { display:flex; align-items:center; gap:7px; font-size:13px; color:var(--text-secondary); }
        .user-meta-item svg { width:15px; height:15px; flex-shrink:0; opacity:0.6; }
        .hero-actions { display:flex; gap:10px; margin-top:18px; }
        .btn-hero { padding:9px 20px; border-radius:10px; font-size:13px; font-weight:600; text-decoration:none; transition:all 0.25s ease; display:inline-flex; align-items:center; gap:7px; }
        .btn-hero-primary { background:linear-gradient(135deg, var(--primary), #9B7CF0); color:#fff; }
        .btn-hero-primary:hover { transform:translateY(-1px); box-shadow:0 6px 24px var(--primary-glow); }
        .btn-hero-ghost { background:rgba(255,255,255,0.04); color:var(--text-secondary); border:1px solid var(--border-strong); }
        .btn-hero-ghost:hover { background:rgba(255,255,255,0.08); color:var(--text); }

        /* Stats row */
        .stats-strip { display:grid; grid-template-columns:repeat(4, 1fr); gap:12px; margin-top:24px; }
        .stat-tile { background:var(--card); border:1px solid var(--border); border-radius:var(--radius-sm); padding:22px 24px; transition:all 0.3s var(--ease); cursor:pointer; position:relative; overflow:hidden; }
        .stat-tile:hover { transform:translateY(-3px); border-color:var(--border-strong); background:var(--card-hover); }
        .stat-tile .stat-icon-wrap { width:40px; height:40px; border-radius:12px; display:flex; align-items:center; justify-content:center; margin-bottom:16px; }
        .stat-tile.s-articles .stat-icon-wrap { background:rgba(123,92,231,0.12); color:#A78BFA; }
        .stat-tile.s-likes .stat-icon-wrap { background:rgba(240,98,142,0.12); color:#F0628E; }
        .stat-tile.s-favs .stat-icon-wrap { background:rgba(212,168,83,0.12); color:var(--accent); }
        .stat-tile.s-reads .stat-icon-wrap { background:rgba(45,212,191,0.12); color:var(--teal); }
        .stat-tile .stat-num { font-size:30px; font-weight:800; letter-spacing:-0.8px; margin-bottom:3px; }
        .stat-tile .stat-desc { font-size:12.5px; color:var(--text-muted); font-weight:500; }
        .stat-tile::after { content:''; position:absolute; right:0; top:0; width:70px; height:70px; border-radius:50%; transform:translate(35%,-35%); opacity:0.04; pointer-events:none; }
        .stat-tile.s-articles::after { background:var(--primary); }
        .stat-tile.s-likes::after { background:var(--rose); }
        .stat-tile.s-favs::after { background:var(--accent); }
        .stat-tile.s-reads::after { background:var(--teal); }

        /* Tabs */
        .content-section { margin-top:28px; }
        .tab-bar { display:flex; gap:4px; padding:5px; background:var(--card); border:1px solid var(--border); border-radius:var(--radius-sm); margin-bottom:20px; }
        .tab-btn { flex:1; padding:11px 16px; border-radius:var(--radius-xs); border:none; background:transparent; color:var(--text-muted); font-size:13px; font-weight:530; cursor:pointer; transition:all 0.2s ease; display:flex; align-items:center; justify-content:center; gap:7px; font-family:var(--font); }
        .tab-btn:hover { color:var(--text); }
        .tab-btn.active { background:rgba(255,255,255,0.05); color:#fff; font-weight:600; }
        .tab-pill { font-size:11px; padding:1px 8px; border-radius:10px; background:rgba(255,255,255,0.05); }

        .tab-panel { display:none; animation:fadeSlide 0.35s var(--ease); }
        .tab-panel.active { display:block; }
        @keyframes fadeSlide { from { opacity:0; transform:translateY(10px); } to { opacity:1; transform:translateY(0); } }

        /* Article cards */
        .article-stack { display:flex; flex-direction:column; gap:8px; }
        .article-row { display:flex; align-items:center; gap:16px; padding:16px 20px; background:var(--card); border:1px solid var(--border); border-radius:var(--radius-sm); transition:all 0.25s var(--ease); text-decoration:none; color:inherit; }
        .article-row:hover { border-color:var(--border-strong); background:var(--card-hover); transform:translateX(3px); }
        .article-row-body { flex:1; min-width:0; }
        .article-row-title { font-size:15px; font-weight:600; margin-bottom:5px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
        .article-row-meta { font-size:12.5px; color:var(--text-muted); display:flex; gap:16px; align-items:center; flex-wrap:wrap; }
        .article-row-meta .am-item { display:flex; align-items:center; gap:4px; }
        .article-row-meta .am-item svg { width:12px; height:12px; opacity:0.5; }
        .article-row-actions { display:flex; gap:8px; flex-shrink:0; }
        .pill-btn { padding:6px 14px; border-radius:20px; font-size:12px; font-weight:500; text-decoration:none; transition:all 0.2s ease; display:inline-flex; align-items:center; gap:4px; }
        .pill-edit { background:rgba(123,92,231,0.12); color:#A78BFA; }
        .pill-edit:hover { background:rgba(123,92,231,0.22); }
        .pill-danger { background:rgba(240,98,142,0.1); color:#F0628E; }
        .pill-danger:hover { background:rgba(240,98,142,0.2); }

        /* Empty */
        .empty-block { text-align:center; padding:56px 24px; }
        .empty-block .empty-icon { width:60px; height:60px; margin:0 auto 18px; border-radius:50%; background:var(--card); border:1px solid var(--border); display:flex; align-items:center; justify-content:center; font-size:26px; opacity:0.35; }
        .empty-block p { color:var(--text-muted); font-size:14px; margin-bottom:18px; }
        .btn { padding:10px 22px; border-radius:10px; font-size:14px; font-weight:600; text-decoration:none; cursor:pointer; transition:all 0.25s ease; border:none; display:inline-block; font-family:var(--font); }
        .btn-primary { background:linear-gradient(135deg, var(--primary), #9B7CF0); color:#fff; }
        .btn-primary:hover { transform:translateY(-1px); box-shadow:0 6px 24px var(--primary-glow); }

        /* Settings */
        .settings-block { margin-bottom:30px; }
        .settings-block h3 { font-size:16px; font-weight:650; margin-bottom:18px; display:flex; align-items:center; gap:10px; letter-spacing:-0.2px; }
        .settings-block h3 .s-dot { width:4px; height:18px; border-radius:4px; background:var(--primary); }
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
        .field { margin-bottom:16px; }
        .field label { display:block; font-size:13px; font-weight:600; color:var(--text-secondary); margin-bottom:6px; }
        .field input { width:100%; padding:11px 14px; border:1.5px solid var(--border); border-radius:var(--radius-xs); font-size:14px; outline:none; transition:all 0.2s ease; background:rgba(255,255,255,0.02); color:var(--text); font-family:var(--font); }
        .field input:focus { border-color:rgba(123,92,231,0.5); box-shadow:0 0 0 3px rgba(123,92,231,0.08); background:rgba(255,255,255,0.04); }
        .field input[type="file"] { padding:9px 12px; font-size:13px; }
        .field input[type="file"]::file-selector-button { padding:6px 14px; border-radius:7px; border:none; background:rgba(123,92,231,0.12); color:#A78BFA; font-size:12px; font-weight:600; cursor:pointer; margin-right:10px; transition:all 0.2s; }
        .field input[type="file"]::file-selector-button:hover { background:rgba(123,92,231,0.22); }
        .field-hint { font-size:11.5px; color:var(--text-muted); margin-top:5px; }

        @media (max-width:860px) {
            .hero-inner { flex-direction:column; text-align:center; }
            .user-name-row { justify-content:center; }
            .user-meta-row { justify-content:center; }
            .hero-actions { justify-content:center; }
            .stats-strip { grid-template-columns:1fr 1fr; }
            .form-grid { grid-template-columns:1fr; }
            .avatar-outer-ring { width:120px; height:120px; }
        }
        @media (max-width:500px) {
            .stats-strip { grid-template-columns:1fr 1fr; gap:8px; }
            .stat-tile { padding:16px; }
            .stat-tile .stat-num { font-size:24px; }
            .hero { padding:28px 20px 24px; }
            .tab-btn { font-size:12px; padding:9px 10px; }
        }
    </style>
</head>
<body>
<div class="bg-scene"></div>
<div class="bg-dots"></div>

<%-- ── Navbar ── --%>
<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">Blog</a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link">首页</a>
        <a href="${pageContext.request.contextPath}/profile" class="nav-link active">个人中心</a>
        <a href="${pageContext.request.contextPath}/publish" class="btn-publish">+ 写文章</a>
        <div class="nav-dropdown">
            <button class="nav-dropdown-btn">
                <c:choose>
                    <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                        <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="user-avatar-xs" alt="" onerror="this.style.display='none';this.nextElementSibling.style.display='flex'"><div class="user-avatar-placeholder-xs" style="display:none">${fn:substring(sessionScope.loginUser.username, 0, 1)}</div>
                    </c:when>
                    <c:otherwise><div class="user-avatar-placeholder-xs">${fn:substring(sessionScope.loginUser.username, 0, 1)}</div></c:otherwise>
                </c:choose>
            </button>
            <div class="nav-dropdown-content">
                <div style="padding:12px 14px;border-bottom:1px solid rgba(255,255,255,0.06);">
                    <div style="font-size:14px;font-weight:600;">${sessionScope.loginUser.username}</div>
                    <div style="font-size:12px;color:var(--text-muted);margin-top:2px;">${sessionScope.loginUser.email != null ? sessionScope.loginUser.email : '未设置邮箱'}</div>
                </div>
                <a href="${pageContext.request.contextPath}/profile" class="nav-dropdown-item">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>个人中心
                </a>
                <a href="${pageContext.request.contextPath}/publish" class="nav-dropdown-item">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M12 5v14M5 12h14"/></svg>写文章
                </a>
                <c:if test="${sessionScope.loginUser.admin}">
                    <a href="${pageContext.request.contextPath}/admin" class="nav-dropdown-item">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>管理后台
                    </a>
                </c:if>
                <div class="nav-dropdown-divider"></div>
                <a href="${pageContext.request.contextPath}/login.jsp" class="nav-dropdown-item" style="color:var(--accent);">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><circle cx="9" cy="8" r="4"/></svg>切换账号
                </a>
                <a href="${pageContext.request.contextPath}/logout" class="nav-dropdown-item" style="color:#F0628E;">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>退出登录
                </a>
            </div>
        </div>
    </div>
</nav>

<div class="page-wrap">
    <%-- Alerts --%>
    <c:if test="${not empty success}"><div class="alert alert-success">${success}</div></c:if>
    <c:if test="${not empty error}"><div class="alert alert-error">${error}</div></c:if>

    <%-- ── Hero Banner ── --%>
    <div class="hero">
        <div class="hero-inner">
            <%-- Avatar with animated ring --%>
            <div class="avatar-block">
                <div class="avatar-outer-ring">
                    <div class="avatar-inner">
                        <c:choose>
                            <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                                <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" alt="" onerror="this.style.display='none';this.parentElement.querySelector('.avatar-ph').style.display='flex'">
                                <span class="avatar-ph" style="display:none">&#128100;</span>
                            </c:when>
                            <c:otherwise><span class="avatar-ph">&#128100;</span></c:otherwise>
                        </c:choose>
                        <label class="avatar-hover" for="quickAvatarInput" title="更换头像"><span>&#128247; 更换</span></label>
                    </div>
                </div>
            </div>
            <%-- User summary --%>
            <div class="user-summary">
                <div class="user-name-row">
                    <span class="user-name">${sessionScope.loginUser.username}</span>
                    <c:choose>
                        <c:when test="${sessionScope.loginUser.superAdmin}"><span class="role-tag role-super">超级管理员</span></c:when>
                        <c:when test="${sessionScope.loginUser.admin}"><span class="role-tag role-admin">管理员</span></c:when>
                        <c:otherwise><span class="role-tag role-user">普通用户</span></c:otherwise>
                    </c:choose>
                </div>
                <div class="user-handle">@${fn:toLowerCase(sessionScope.loginUser.username)}</div>
                <div class="user-meta-row">
                    <c:if test="${not empty sessionScope.loginUser.email}">
                        <span class="user-meta-item">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg>
                            ${sessionScope.loginUser.email}
                        </span>
                    </c:if>
                    <c:if test="${not empty sessionScope.loginUser.createdAt}">
                        <span class="user-meta-item">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>
                            加入于 ${fn:substring(sessionScope.loginUser.createdAt.toString(), 0, 10)}
                        </span>
                    </c:if>
                </div>
                <div class="hero-actions">
                    <a href="${pageContext.request.contextPath}/publish" class="btn-hero btn-hero-primary">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" width="15" height="15"><path d="M12 5v14M5 12h14"/></svg>
                        写文章
                    </a>
                    <c:if test="${sessionScope.loginUser.admin}">
                        <a href="${pageContext.request.contextPath}/admin" class="btn-hero btn-hero-ghost">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                            管理后台
                        </a>
                    </c:if>
                </div>
            </div>
        </div>
    </div>

    <%-- Hidden form for quick avatar upload from hero --%>
    <form id="quickAvatarForm" action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data" style="display:none;">
        <input type="hidden" name="action" value="uploadAvatar">
        <input type="file" id="quickAvatarInput" name="avatar" accept="image/*" onchange="document.getElementById('quickAvatarForm').submit();">
    </form>

    <%-- ── Stats Strip ── --%>
    <div class="stats-strip">
        <div class="stat-tile s-articles" onclick="switchTab('panel-articles')">
            <div class="stat-icon-wrap">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
            </div>
            <div class="stat-num">${statArticles}</div>
            <div class="stat-desc">发表文章</div>
        </div>
        <div class="stat-tile s-likes" onclick="switchTab('panel-liked')">
            <div class="stat-icon-wrap">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
            </div>
            <div class="stat-num">${statLikes}</div>
            <div class="stat-desc">获赞总数</div>
        </div>
        <div class="stat-tile s-favs" onclick="switchTab('panel-favorites')">
            <div class="stat-icon-wrap">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
            </div>
            <div class="stat-num">${statFavs}</div>
            <div class="stat-desc">收藏文章</div>
        </div>
        <div class="stat-tile s-reads">
            <div class="stat-icon-wrap">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="20" height="20"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
            </div>
            <div class="stat-num">${statReads}</div>
            <div class="stat-desc">总阅读量</div>
        </div>
    </div>

    <%-- ── Content Section with Tabs ── --%>
    <div class="content-section">
        <div class="tab-bar">
            <button class="tab-btn active" onclick="switchTab('panel-articles')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                我的文章 <span class="tab-pill">${statArticles}</span>
            </button>
            <button class="tab-btn" onclick="switchTab('panel-favorites')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                我的收藏 <span class="tab-pill">${statFavs}</span>
            </button>
            <button class="tab-btn" onclick="switchTab('panel-liked')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                赞过文章 <span class="tab-pill">${fn:length(likedArticles)}</span>
            </button>
            <button class="tab-btn" onclick="switchTab('panel-settings')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
                账号设置
            </button>
        </div>

        <%-- ◇ My Articles ◇ --%>
        <div id="panel-articles" class="tab-panel active">
            <c:choose>
                <c:when test="${not empty myArticles && fn:length(myArticles) > 0}">
                    <div class="article-stack">
                        <c:forEach var="a" items="${myArticles}">
                            <a href="${pageContext.request.contextPath}/article?id=${a.id}" class="article-row">
                                <div class="article-row-body">
                                    <div class="article-row-title">${a.title}</div>
                                    <div class="article-row-meta">
                                        <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg> ${a.createdAt}</span>
                                        <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg> ${a.readCount}</span>
                                        <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg> ${a.likeCount}</span>
                                        <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg> ${a.commentCount}</span>
                                    </div>
                                </div>
                                <div class="article-row-actions" onclick="event.preventDefault();">
                                    <a href="${pageContext.request.contextPath}/updateArticle?id=${a.id}" class="pill-btn pill-edit">编辑</a>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-block">
                        <div class="empty-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="30" height="30"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg></div>
                        <p>还没有发表过文章</p>
                        <a href="${pageContext.request.contextPath}/publish" class="btn btn-primary">开始创作第一篇</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- ◇ Favorites ◇ --%>
        <div id="panel-favorites" class="tab-panel">
            <c:choose>
                <c:when test="${not empty favorites && fn:length(favorites) > 0}">
                    <div class="article-stack">
                        <c:forEach var="a" items="${favorites}">
                            <a href="${pageContext.request.contextPath}/article?id=${a.id}" class="article-row">
                                <div class="article-row-body">
                                    <div class="article-row-title">${a.title}</div>
                                    <div class="article-row-meta">
                                        <span class="am-item">作者: ${a.authorName}</span>
                                        <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg> ${a.createdAt}</span>
                                    </div>
                                </div>
                                <div class="article-row-actions" onclick="event.preventDefault();">
                                    <a href="${pageContext.request.contextPath}/favorite?id=${a.id}&action=remove" class="pill-btn pill-danger" onclick="return confirm('确定取消收藏《${a.title}》吗？')">取消收藏</a>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-block">
                        <div class="empty-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="30" height="30"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg></div>
                        <p>还没有收藏任何文章</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- ◇ Liked Articles ◇ --%>
        <div id="panel-liked" class="tab-panel">
            <c:choose>
                <c:when test="${not empty likedArticles && fn:length(likedArticles) > 0}">
                    <div class="article-stack">
                        <c:forEach var="a" items="${likedArticles}">
                            <a href="${pageContext.request.contextPath}/article?id=${a.id}" class="article-row">
                                <div class="article-row-body">
                                    <div class="article-row-title">${a.title}</div>
                                    <div class="article-row-meta">
                                        <span class="am-item">作者: ${a.authorName}</span>
                                        <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="4" width="18" height="18" rx="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg> ${a.createdAt}</span>
                                    </div>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-block">
                        <div class="empty-icon"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="30" height="30"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg></div>
                        <p>还没有点赞任何文章</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- ◇ Settings ◇ --%>
        <div id="panel-settings" class="tab-panel">
            <div class="settings-block">
                <h3><span class="s-dot"></span>修改个人信息</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post">
                    <input type="hidden" name="action" value="updateInfo">
                    <div class="form-grid">
                        <div class="field">
                            <label>用户名</label>
                            <input type="text" name="username" value="${sessionScope.loginUser.username}" required>
                        </div>
                        <div class="field">
                            <label>邮箱</label>
                            <input type="email" name="email" value="${sessionScope.loginUser.email}" placeholder="your@email.com">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">保存信息</button>
                </form>
            </div>

            <div class="settings-block">
                <h3><span class="s-dot"></span>修改密码</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post">
                    <input type="hidden" name="action" value="updatePassword">
                    <div class="form-grid">
                        <div class="field">
                            <label>当前密码</label>
                            <input type="password" name="oldPassword" required placeholder="请输入当前密码">
                        </div>
                        <div class="field">
                            <label>新密码</label>
                            <input type="password" name="newPassword" required placeholder="请输入新密码">
                        </div>
                    </div>
                    <div class="field">
                        <label>确认新密码</label>
                        <input type="password" name="confirmPassword" required placeholder="请再次输入新密码">
                    </div>
                    <button type="submit" class="btn btn-primary">修改密码</button>
                </form>
            </div>

            <div class="settings-block">
                <h3><span class="s-dot"></span>更换头像</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="uploadAvatar">
                    <div class="field">
                        <label>选择新头像</label>
                        <input type="file" name="avatar" accept="image/*" required>
                        <div class="field-hint">支持 JPG、PNG、GIF、WebP 格式，最大 5MB</div>
                    </div>
                    <button type="submit" class="btn btn-primary">上传头像</button>
                </form>
            </div>
        </div>
    </div>
</div>

<script>
function switchTab(panelId) {
    document.querySelectorAll('.tab-bar .tab-btn').forEach(b => b.classList.remove('active'));
    document.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
    var targetBtn = document.querySelector('.tab-btn[onclick="switchTab(\'' + panelId + '\')"]');
    if (targetBtn) targetBtn.classList.add('active');
    var targetPanel = document.getElementById(panelId);
    if (targetPanel) targetPanel.classList.add('active');
}
</script>
</body>
</html>