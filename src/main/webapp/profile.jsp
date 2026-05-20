<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>个人中心 — 博客系统</title>
    <style>
        :root {
            --primary: #7C3AED;
            --primary-light: #A78BFA;
            --primary-soft: rgba(124,58,237,0.15);
            --accent: #D4A853;
            --accent-soft: rgba(212,168,83,0.12);
            --green: #34D399;
            --green-soft: rgba(52,211,153,0.12);
            --rose: #F472B6;
            --rose-soft: rgba(244,114,182,0.12);
            --blue: #60A5FA;
            --blue-soft: rgba(96,165,250,0.12);
            --red: #EF4444;
            --red-soft: rgba(239,68,68,0.12);
            --bg: #09090B;
            --surface: #131318;
            --surface-hover: #1A1A22;
            --card: rgba(255,255,255,0.03);
            --card-hover: rgba(255,255,255,0.05);
            --text: #FAFAFA;
            --text-secondary: #A1A1AA;
            --text-muted: #71717A;
            --border: rgba(255,255,255,0.06);
            --border-strong: rgba(255,255,255,0.10);
            --radius: 20px;
            --radius-sm: 14px;
            --radius-xs: 10px;
            --transition: 0.3s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family: 'Inter', 'PingFang SC', 'Microsoft YaHei', system-ui, -apple-system, sans-serif;
            background: var(--bg);
            color: var(--text);
            min-height: 100vh;
            -webkit-font-smoothing: antialiased;
        }

        /* ── Ambient background ── */
        .bg-ambient { position:fixed; inset:0; pointer-events:none; z-index:0; overflow:hidden; }
        .bg-ambient::before {
            content:''; position:absolute; width:800px; height:800px;
            background:radial-gradient(circle, rgba(124,58,237,0.08) 0%, transparent 70%);
            top:-300px; right:-200px; border-radius:50%;
        }
        .bg-ambient::after {
            content:''; position:absolute; width:600px; height:600px;
            background:radial-gradient(circle, rgba(212,168,83,0.05) 0%, transparent 70%);
            bottom:-200px; left:-150px; border-radius:50%;
        }
        .bg-grid {
            position:fixed; inset:0; pointer-events:none; z-index:0; opacity:0.015;
            background-image: linear-gradient(rgba(255,255,255,0.1) 1px, transparent 1px),
                              linear-gradient(90deg, rgba(255,255,255,0.1) 1px, transparent 1px);
            background-size: 60px 60px;
        }

        /* ── Navbar ── */
        .navbar { position:sticky; top:0; z-index:100; background:rgba(9,9,11,0.85); backdrop-filter:blur(24px) saturate(180%); border-bottom:1px solid var(--border); padding:0 24px; }
        .navbar-inner { max-width:1200px; margin:0 auto; display:flex; align-items:center; height:60px; gap:8px; }
        .nav-brand { font-size:18px; font-weight:700; color:var(--text); text-decoration:none; letter-spacing:-0.3px; background:linear-gradient(135deg, var(--primary-light), var(--accent)); -webkit-background-clip:text; -webkit-text-fill-color:transparent; margin-right:auto; }
        .nav-link { padding:7px 16px; border-radius:20px; color:var(--text-secondary); text-decoration:none; font-size:13px; font-weight:500; transition:var(--transition); }
        .nav-link:hover { color:var(--text); background:rgba(255,255,255,0.06); }
        .nav-link.active { color:var(--primary-light); background:var(--primary-soft); }
        .btn-publish { padding:7px 18px; border-radius:20px; background:linear-gradient(135deg, var(--primary), var(--primary-light)); color:#fff; text-decoration:none; font-size:13px; font-weight:600; transition:var(--transition); }
        .btn-publish:hover { transform:translateY(-1px); box-shadow:0 4px 16px rgba(124,58,237,0.35); }
        .nav-dropdown { position:relative; display:inline-flex; align-items:center; }
        .nav-dropdown-btn { padding:4px; border-radius:50%; transition:var(--transition); cursor:pointer; background:none; border:none; }
        .nav-dropdown-btn:hover { background:rgba(255,255,255,0.08); }
        .nav-dropdown-content { position:absolute; top:calc(100% + 8px); right:0; min-width:200px; background:var(--surface); border:1px solid var(--border-strong); border-radius:var(--radius-sm); box-shadow:0 16px 48px rgba(0,0,0,0.4); opacity:0; visibility:hidden; transform:translateY(-8px); transition:all 0.25s cubic-bezier(0.4,0,0.2,1); z-index:101; }
        .nav-dropdown:hover .nav-dropdown-content, .nav-dropdown:focus-within .nav-dropdown-content { opacity:1; visibility:visible; transform:translateY(0); }
        .nav-dropdown-item { display:flex; align-items:center; gap:10px; padding:10px 14px; color:var(--text-secondary); text-decoration:none; font-size:13px; transition:var(--transition); }
        .nav-dropdown-item:hover { background:rgba(255,255,255,0.06); color:var(--text); }
        .nav-dropdown-divider { height:1px; background:var(--border); margin:6px 0; }
        .user-avatar-xs { width:32px; height:32px; border-radius:50%; border:2px solid var(--primary-light); object-fit:cover; }
        .user-avatar-placeholder-xs { width:32px; height:32px; border-radius:50%; background:linear-gradient(135deg, var(--primary), var(--primary-light)); display:flex; align-items:center; justify-content:center; color:#fff; font-size:13px; font-weight:700; }

        /* ── Alert ── */
        .alert { padding:14px 18px; border-radius:var(--radius-xs); font-size:13.5px; margin-bottom:24px; display:flex; align-items:center; gap:8px; animation:slideDown 0.3s ease; }
        @keyframes slideDown { from { opacity:0; transform:translateY(-10px); } to { opacity:1; transform:translateY(0); } }
        .alert-error { background:rgba(239,68,68,0.1); color:var(--red); border:1px solid rgba(239,68,68,0.2); }
        .alert-success { background:rgba(52,211,153,0.1); color:var(--green); border:1px solid rgba(52,211,153,0.2); }

        /* ── Main Layout ── */
        .container { max-width:1100px; margin:0 auto; padding:36px 24px 60px; position:relative; z-index:1; display:grid; grid-template-columns:280px 1fr; gap:32px; align-items:start; }

        /* ── Left Sidebar ── */
        .sidebar { position:sticky; top:92px; }
        .avatar-card {
            background:var(--card); border:1px solid var(--border); border-radius:var(--radius);
            padding:32px 24px; text-align:center; position:relative; overflow:hidden;
            transition:var(--transition);
        }
        .avatar-card::before {
            content:''; position:absolute; inset:0;
            background:radial-gradient(ellipse at 50% 20%, rgba(124,58,237,0.08) 0%, transparent 60%);
            pointer-events:none;
        }
        .avatar-ring {
            position:relative; width:140px; height:140px; margin:0 auto 20px; border-radius:50%;
            padding:4px;
            background:linear-gradient(135deg, var(--primary), var(--accent), var(--primary-light));
        }
        .avatar-ring-inner {
            width:100%; height:100%; border-radius:50%; overflow:hidden;
            background:var(--surface); display:flex; align-items:center; justify-content:center;
            position:relative;
        }
        .avatar-ring-inner img { width:100%; height:100%; object-fit:cover; }
        .avatar-placeholder-lg { font-size:56px; color:var(--primary-light); opacity:0.6; }
        .avatar-upload-overlay {
            position:absolute; inset:0; background:rgba(0,0,0,0.55); border-radius:50%;
            display:flex; align-items:center; justify-content:center; opacity:0;
            transition:var(--transition); cursor:pointer;
        }
        .avatar-ring-inner:hover .avatar-upload-overlay { opacity:1; }
        .avatar-upload-overlay span { font-size:12px; font-weight:600; color:#fff; }

        .sidebar-username { font-size:20px; font-weight:700; letter-spacing:-0.3px; margin-bottom:2px; position:relative; }
        .sidebar-handle { font-size:13px; color:var(--text-muted); margin-bottom:12px; }
        .sidebar-email { font-size:13px; color:var(--text-secondary); margin-bottom:4px; display:flex; align-items:center; justify-content:center; gap:6px; }
        .sidebar-joined { font-size:12px; color:var(--text-muted); margin-bottom:16px; }

        /* ── Role badge ── */
        .role-badge { display:inline-block; padding:4px 14px; border-radius:16px; font-size:11.5px; font-weight:600; letter-spacing:0.3px; }
        .role-super { background:rgba(239,68,68,0.12); color:#F87171; }
        .role-admin { background:rgba(212,168,83,0.12); color:var(--accent); }
        .role-user { background:var(--primary-soft); color:var(--primary-light); }

        .sidebar-divider { height:1px; background:var(--border); margin:16px 0; }

        .sidebar-actions { display:flex; flex-direction:column; gap:8px; }
        .sidebar-action {
            display:flex; align-items:center; justify-content:center; gap:8px;
            padding:10px; border-radius:var(--radius-xs); font-size:13px; font-weight:500;
            text-decoration:none; color:var(--text-secondary); transition:var(--transition);
        }
        .sidebar-action:hover { background:var(--card-hover); color:var(--text); }
        .sidebar-action.primary {
            background:linear-gradient(135deg, var(--primary), var(--primary-light));
            color:#fff; font-weight:600;
        }
        .sidebar-action.primary:hover { transform:translateY(-1px); box-shadow:0 4px 16px rgba(124,58,237,0.35); }

        /* ── Right Main ── */
        .main-content { min-width:0; }

        /* ── Stats Grid ── */
        .stats-grid { display:grid; grid-template-columns:repeat(4, 1fr); gap:12px; margin-bottom:24px; }
        .stat-card {
            background:var(--card); border:1px solid var(--border); border-radius:var(--radius-sm);
            padding:20px; transition:var(--transition); cursor:default; position:relative; overflow:hidden;
        }
        .stat-card:hover { transform:translateY(-2px); border-color:var(--border-strong); background:var(--card-hover); }
        .stat-card::after {
            content:''; position:absolute; top:0; right:0; width:80px; height:80px;
            border-radius:50%; transform:translate(30%, -40%); opacity:0.06; pointer-events:none;
        }
        .stat-card.articles::after { background:var(--primary); }
        .stat-card.likes::after { background:var(--rose); }
        .stat-card.favs::after { background:var(--accent); }
        .stat-card.reads::after { background:var(--blue); }
        .stat-icon { width:36px; height:36px; border-radius:10px; display:flex; align-items:center; justify-content:center; margin-bottom:14px; font-size:16px; }
        .stat-card.articles .stat-icon { background:var(--primary-soft); color:var(--primary-light); }
        .stat-card.likes .stat-icon { background:var(--rose-soft); color:var(--rose); }
        .stat-card.favs .stat-icon { background:var(--accent-soft); color:var(--accent); }
        .stat-card.reads .stat-icon { background:var(--blue-soft); color:var(--blue); }
        .stat-value { font-size:26px; font-weight:800; letter-spacing:-0.5px; margin-bottom:2px; }
        .stat-label { font-size:12.5px; color:var(--text-muted); font-weight:500; }

        /* ── Tab Navigation ── */
        .tab-nav {
            display:flex; gap:4px; padding:4px; background:var(--card); border:1px solid var(--border);
            border-radius:var(--radius-sm); margin-bottom:20px;
        }
        .tab-btn {
            flex:1; padding:10px 16px; border-radius:var(--radius-xs); border:none; background:transparent;
            color:var(--text-muted); font-size:13px; font-weight:500; cursor:pointer;
            transition:var(--transition); display:flex; align-items:center; justify-content:center; gap:6px;
        }
        .tab-btn:hover { color:var(--text); }
        .tab-btn.active { background:rgba(255,255,255,0.06); color:var(--text); font-weight:600; }
        .tab-count { font-size:11px; padding:1px 8px; border-radius:10px; background:rgba(255,255,255,0.06); }

        /* ── Tab Content ── */
        .tab-panel { display:none; animation:fadeSlideIn 0.35s ease; }
        .tab-panel.active { display:block; }
        @keyframes fadeSlideIn { from { opacity:0; transform:translateY(8px); } to { opacity:1; transform:translateY(0); } }

        /* ── Article List ── */
        .article-grid { display:flex; flex-direction:column; gap:10px; }
        .article-card {
            display:flex; align-items:center; gap:16px; padding:16px 20px;
            background:var(--card); border:1px solid var(--border); border-radius:var(--radius-sm);
            transition:var(--transition); text-decoration:none; color:inherit;
        }
        .article-card:hover { border-color:var(--border-strong); background:var(--card-hover); transform:translateX(4px); }
        .article-card-body { flex:1; min-width:0; }
        .article-card-title { font-size:15px; font-weight:600; margin-bottom:4px; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; }
        .article-card-meta { font-size:12.5px; color:var(--text-muted); display:flex; gap:14px; flex-wrap:wrap; }
        .article-card-meta span { display:flex; align-items:center; gap:4px; }
        .article-card-stat { display:flex; align-items:center; gap:3px; font-size:12px; color:var(--text-muted); }
        .article-card-actions { display:flex; gap:8px; flex-shrink:0; }
        .btn-sm {
            padding:6px 14px; border-radius:20px; font-size:12px; font-weight:500; text-decoration:none;
            transition:var(--transition); border:none; cursor:pointer; display:inline-flex; align-items:center; gap:4px;
        }
        .btn-sm-edit { background:var(--primary-soft); color:var(--primary-light); }
        .btn-sm-edit:hover { background:rgba(124,58,237,0.25); }
        .btn-sm-danger { background:var(--red-soft); color:#F87171; }
        .btn-sm-danger:hover { background:rgba(239,68,68,0.2); }

        /* ── Empty State ── */
        .empty-state { text-align:center; padding:48px 24px; }
        .empty-state-icon { width:56px; height:56px; margin:0 auto 16px; border-radius:50%; background:var(--card); display:flex; align-items:center; justify-content:center; font-size:24px; opacity:0.4; }
        .empty-state p { color:var(--text-muted); font-size:14px; margin-bottom:16px; }
        .btn { padding:10px 24px; border-radius:20px; font-size:14px; font-weight:600; text-decoration:none; cursor:pointer; transition:var(--transition); border:none; display:inline-block; }
        .btn-primary { background:linear-gradient(135deg, var(--primary), var(--primary-light)); color:#fff; }
        .btn-primary:hover { transform:translateY(-1px); box-shadow:0 4px 16px rgba(124,58,237,0.35); }

        /* ── Settings Forms ── */
        .settings-section { margin-bottom:28px; }
        .settings-section h3 {
            font-size:15px; font-weight:600; margin-bottom:18px; display:flex; align-items:center; gap:8px;
        }
        .settings-section h3 .section-dot { width:4px; height:18px; background:var(--primary); border-radius:4px; }
        .form-row { display:grid; grid-template-columns:1fr 1fr; gap:14px; }
        .form-group { margin-bottom:16px; }
        .form-group label { display:block; font-size:13px; font-weight:600; color:var(--text-secondary); margin-bottom:6px; }
        .form-group input, .form-group textarea {
            width:100%; padding:11px 14px; border:1.5px solid var(--border); border-radius:var(--radius-xs);
            font-size:14px; outline:none; transition:var(--transition); background:var(--surface); color:var(--text);
            font-family:inherit;
        }
        .form-group input:focus { border-color:var(--primary); box-shadow:0 0 0 3px var(--primary-soft); }
        .form-group input[type="file"] { padding:9px 12px; font-size:13px; }
        .form-group input[type="file"]::file-selector-button {
            padding:6px 14px; border-radius:6px; border:none; background:var(--primary-soft);
            color:var(--primary-light); font-size:12px; font-weight:600; cursor:pointer; margin-right:10px;
            transition:var(--transition);
        }
        .form-group input[type="file"]::file-selector-button:hover { background:rgba(124,58,237,0.25); }

        /* ── Responsive ── */
        @media (max-width:900px) {
            .container { grid-template-columns:1fr; }
            .sidebar { position:static; }
            .stats-grid { grid-template-columns:repeat(2, 1fr); }
            .avatar-ring { width:100px; height:100px; }
            .avatar-card { padding:24px 20px; }
        }
        @media (max-width:500px) {
            .stats-grid { grid-template-columns:1fr 1fr; gap:8px; }
            .stat-card { padding:14px; }
            .stat-value { font-size:22px; }
            .form-row { grid-template-columns:1fr; }
            .tab-btn { font-size:12px; padding:8px 10px; }
            .article-card { flex-direction:column; align-items:flex-start; gap:10px; }
            .article-card-actions { align-self:flex-end; }
        }
    </style>
</head>
<body>
<div class="bg-ambient"></div>
<div class="bg-grid"></div>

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
                        <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="user-avatar-xs" alt="avatar" onerror="this.style.display='none';this.nextElementSibling.style.display='flex'"><div class="user-avatar-placeholder-xs" style="display:none">${fn:substring(sessionScope.loginUser.username, 0, 1)}</div>
                    </c:when>
                    <c:otherwise>
                        <div class="user-avatar-placeholder-xs">${fn:substring(sessionScope.loginUser.username, 0, 1)}</div>
                    </c:otherwise>
                </c:choose>
            </button>
            <div class="nav-dropdown-content">
                <div style="padding:12px 14px;border-bottom:1px solid var(--border);">
                    <div style="font-size:14px;font-weight:600;">${sessionScope.loginUser.username}</div>
                    <div style="font-size:12px;color:var(--text-muted);margin-top:2px;">${sessionScope.loginUser.email != null ? sessionScope.loginUser.email : '未设置邮箱'}</div>
                </div>
                <a href="${pageContext.request.contextPath}/profile" class="nav-dropdown-item">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>
                    个人中心
                </a>
                <a href="${pageContext.request.contextPath}/publish" class="nav-dropdown-item">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M12 5v14M5 12h14"/></svg>
                    写文章
                </a>
                <c:if test="${sessionScope.loginUser.admin}">
                    <a href="${pageContext.request.contextPath}/admin" class="nav-dropdown-item">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                        管理后台
                    </a>
                </c:if>
                <div class="nav-dropdown-divider"></div>
                <a href="${pageContext.request.contextPath}/login.jsp" class="nav-dropdown-item" style="color:var(--accent);">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M18 8A6 6 0 0 0 6 8c0 7-3 9-3 9h18s-3-2-3-9"/><circle cx="9" cy="8" r="4"/></svg>
                    切换账号
                </a>
                <a href="${pageContext.request.contextPath}/logout" class="nav-dropdown-item" style="color:#F87171;">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>
                    退出登录
                </a>
            </div>
        </div>
    </div>
</nav>

<%-- ── Main Layout ── --%>
<div class="container">
    <%-- ◇ Left Sidebar ◇ --%>
    <aside class="sidebar">
        <div class="avatar-card">
            <div class="avatar-ring">
                <div class="avatar-ring-inner">
                    <c:choose>
                        <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                            <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" alt="avatar" onerror="this.style.display='none';this.parentElement.querySelector('.avatar-placeholder-lg').style.display='flex'">
                            <div class="avatar-placeholder-lg" style="display:none">&#128100;</div>
                        </c:when>
                        <c:otherwise>
                            <span class="avatar-placeholder-lg">&#128100;</span>
                        </c:otherwise>
                    </c:choose>
                    <label class="avatar-upload-overlay" for="sidebarAvatarUpload" title="更换头像">
                        <span>&#128247; 更换</span>
                    </label>
                </div>
            </div>
            <div class="sidebar-username">${sessionScope.loginUser.username}</div>
            <div class="sidebar-handle">@${fn:toLowerCase(sessionScope.loginUser.username)}</div>
            <c:choose>
                <c:when test="${sessionScope.loginUser.superAdmin}"><span class="role-badge role-super">超级管理员</span></c:when>
                <c:when test="${sessionScope.loginUser.admin}"><span class="role-badge role-admin">管理员</span></c:when>
                <c:otherwise><span class="role-badge role-user">普通用户</span></c:otherwise>
            </c:choose>
            <div class="sidebar-divider"></div>
            <c:if test="${not empty sessionScope.loginUser.email}">
                <div class="sidebar-email">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-8.97 5.7a1.94 1.94 0 0 1-2.06 0L2 7"/></svg>
                    ${sessionScope.loginUser.email}
                </div>
            </c:if>
            <c:if test="${not empty sessionScope.loginUser.createdAt}">
                <div class="sidebar-joined">
                    加入于 ${fn:substring(sessionScope.loginUser.createdAt.toString(), 0, 10)}
                </div>
            </c:if>
            <div class="sidebar-actions">
                <a href="${pageContext.request.contextPath}/publish" class="sidebar-action primary">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" width="16" height="16"><path d="M12 5v14M5 12h14"/></svg>
                    发布文章
                </a>
                <c:if test="${sessionScope.loginUser.admin}">
                    <a href="${pageContext.request.contextPath}/admin" class="sidebar-action">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="16" height="16"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>
                        管理后台
                    </a>
                </c:if>
            </div>
        </div>

        <%-- Hidden form for sidebar avatar upload --%>
        <form id="sidebarAvatarForm" action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data" style="display:none;">
            <input type="hidden" name="action" value="uploadAvatar">
            <input type="file" id="sidebarAvatarUpload" name="avatar" accept="image/*" onchange="document.getElementById('sidebarAvatarForm').submit();">
        </form>
    </aside>

    <%-- ◇ Right Main Content ◇ --%>
    <main class="main-content">
        <%-- Alerts --%>
        <c:if test="${not empty success}"><div class="alert alert-success">${success}</div></c:if>
        <c:if test="${not empty error}"><div class="alert alert-error">${error}</div></c:if>

        <%-- Stats Grid --%>
        <div class="stats-grid">
            <div class="stat-card articles" onclick="switchTab('tab-articles')">
                <div class="stat-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
                </div>
                <div class="stat-value">${statArticles}</div>
                <div class="stat-label">发表文章</div>
            </div>
            <div class="stat-card likes">
                <div class="stat-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                </div>
                <div class="stat-value">${statLikes}</div>
                <div class="stat-label">获赞总数</div>
            </div>
            <div class="stat-card favs">
                <div class="stat-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                </div>
                <div class="stat-value">${statFavs}</div>
                <div class="stat-label">收藏文章</div>
            </div>
            <div class="stat-card reads">
                <div class="stat-icon">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="18" height="18"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                </div>
                <div class="stat-value">${statReads}</div>
                <div class="stat-label">总阅读量</div>
            </div>
        </div>

        <%-- Tab Navigation ──%>
        <nav class="tab-nav">
            <button class="tab-btn active" onclick="switchTab('tab-articles')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                我的文章
                <span class="tab-count">${statArticles}</span>
            </button>
            <button class="tab-btn" onclick="switchTab('tab-favorites')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                我的收藏
                <span class="tab-count">${statFavs}</span>
            </button>
            <button class="tab-btn" onclick="switchTab('tab-liked')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                赞过文章
                <span class="tab-count">${fn:length(likedArticles)}</span>
            </button>
            <button class="tab-btn" onclick="switchTab('tab-settings')">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="15" height="15"><circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06A1.65 1.65 0 0 0 4.68 15a1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06A1.65 1.65 0 0 0 9 4.68a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06A1.65 1.65 0 0 0 19.4 9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z"/></svg>
                账号设置
            </button>
        </nav>

        <%-- ◇ Tab: My Articles ◇ --%>
        <div id="tab-articles" class="tab-panel active">
            <c:choose>
                <c:when test="${not empty myArticles && fn:length(myArticles) > 0}">
                    <div class="article-grid">
                        <c:forEach var="article" items="${myArticles}">
                            <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="article-card">
                                <div class="article-card-body">
                                    <div class="article-card-title">${article.title}</div>
                                    <div class="article-card-meta">
                                        <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg> ${article.createdAt}</span>
                                        <span class="article-card-stat"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg> ${article.readCount}</span>
                                        <span class="article-card-stat"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg> ${article.likeCount}</span>
                                        <span class="article-card-stat"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13"><path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/></svg> ${article.commentCount}</span>
                                    </div>
                                </div>
                                <div class="article-card-actions" onclick="event.preventDefault();">
                                    <a href="${pageContext.request.contextPath}/updateArticle?id=${article.id}" class="btn-sm btn-sm-edit">编辑</a>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">
                        <div class="empty-state-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="28" height="28"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>
                        </div>
                        <p>还没有发表过文章</p>
                        <a href="${pageContext.request.contextPath}/publish" class="btn btn-primary">开始创作</a>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- ◇ Tab: Favorites ◇ --%>
        <div id="tab-favorites" class="tab-panel">
            <c:choose>
                <c:when test="${not empty favorites && fn:length(favorites) > 0}">
                    <div class="article-grid">
                        <c:forEach var="article" items="${favorites}">
                            <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="article-card">
                                <div class="article-card-body">
                                    <div class="article-card-title">${article.title}</div>
                                    <div class="article-card-meta">
                                        <span>作者: ${article.authorName}</span>
                                        <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg> ${article.createdAt}</span>
                                    </div>
                                </div>
                                <div class="article-card-actions" onclick="event.preventDefault();">
                                    <a href="${pageContext.request.contextPath}/favorite?id=${article.id}&action=remove" class="btn-sm btn-sm-danger" onclick="return confirm('确定取消收藏《${article.title}》吗？')">取消收藏</a>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">
                        <div class="empty-state-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="28" height="28"><polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2"/></svg>
                        </div>
                        <p>还没有收藏任何文章</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- ◇ Tab: Liked Articles ◇ --%>
        <div id="tab-liked" class="tab-panel">
            <c:choose>
                <c:when test="${not empty likedArticles && fn:length(likedArticles) > 0}">
                    <div class="article-grid">
                        <c:forEach var="article" items="${likedArticles}">
                            <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="article-card">
                                <div class="article-card-body">
                                    <div class="article-card-title">${article.title}</div>
                                    <div class="article-card-meta">
                                        <span>作者: ${article.authorName}</span>
                                        <span><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13"><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg> ${article.createdAt}</span>
                                    </div>
                                </div>
                            </a>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="empty-state">
                        <div class="empty-state-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" width="28" height="28"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                        </div>
                        <p>还没有点赞任何文章</p>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>

        <%-- ◇ Tab: Settings ◇ --%>
        <div id="tab-settings" class="tab-panel">
            <div class="settings-section">
                <h3><span class="section-dot"></span>修改个人信息</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post">
                    <input type="hidden" name="action" value="updateInfo">
                    <div class="form-row">
                        <div class="form-group">
                            <label>用户名</label>
                            <input type="text" name="username" value="${sessionScope.loginUser.username}" required>
                        </div>
                        <div class="form-group">
                            <label>邮箱</label>
                            <input type="email" name="email" value="${sessionScope.loginUser.email}" placeholder="your@email.com">
                        </div>
                    </div>
                    <button type="submit" class="btn btn-primary">保存信息</button>
                </form>
            </div>

            <div class="settings-section">
                <h3><span class="section-dot"></span>修改密码</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post">
                    <input type="hidden" name="action" value="updatePassword">
                    <div class="form-row">
                        <div class="form-group">
                            <label>当前密码</label>
                            <input type="password" name="oldPassword" required placeholder="请输入当前密码">
                        </div>
                        <div class="form-group">
                            <label>新密码</label>
                            <input type="password" name="newPassword" required placeholder="请输入新密码">
                        </div>
                    </div>
                    <div class="form-group">
                        <label>确认新密码</label>
                        <input type="password" name="confirmPassword" required placeholder="请再次输入新密码">
                    </div>
                    <button type="submit" class="btn btn-primary">修改密码</button>
                </form>
            </div>

            <div class="settings-section">
                <h3><span class="section-dot"></span>更换头像</h3>
                <form action="${pageContext.request.contextPath}/profile" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="action" value="uploadAvatar">
                    <div class="form-group">
                        <label>选择新头像</label>
                        <input type="file" name="avatar" accept="image/*" required>
                        <div style="font-size:12px;color:var(--text-muted);margin-top:6px;">支持 JPG、PNG、GIF、WebP 格式 · 最大 5MB</div>
                    </div>
                    <button type="submit" class="btn btn-primary">上传头像</button>
                </form>
            </div>
        </div>
    </main>
</div>

<script>
function switchTab(tabId) {
    document.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
    document.querySelectorAll('.tab-panel').forEach(p => p.classList.remove('active'));
    document.querySelector('.tab-btn[onclick="switchTab(\'' + tabId + '\')"]').classList.add('active');
    document.getElementById(tabId).classList.add('active');
}
</script>
</body>
</html>