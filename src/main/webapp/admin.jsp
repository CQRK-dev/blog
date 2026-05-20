<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>管理后台 — Blog</title>
    <style>
        /* ========== 全局配色变量 ========== */
        :root {
            --primary: #7C6FF0;

            --primary-glow: rgba(124,111,240,0.35);
            --primary-dim: rgba(124,111,240,0.12);
            --accent: #F062A0;
            --accent-yellow: #F5C842;
            --green: #3DD6A6;
            --green-dim: rgba(61,214,166,0.12);
            --red: #F5526E;
            --red-dim: rgba(245,82,110,0.1);
            --bg: #06050F;
            --surface: #0D0B1B;
            --card: rgba(255,255,255,0.025);
            --card-hover: rgba(255,255,255,0.04);
            --text: #EDECF2;
            --text-secondary: #9898B0;
            --text-muted: #5E5E78;
            --border: rgba(255,255,255,0.06);
            --border-light: rgba(255,255,255,0.1);
            --radius: 16px;
            --radius-sm: 12px;
            --radius-xs: 9px;
            --transition: 0.22s cubic-bezier(0.16,1,0.3,1);
            --font: 'Inter','SF Pro Display','PingFang SC','Microsoft YaHei',system-ui,-apple-system,sans-serif;
        }

        /* ========== 全局重置 ========== */
        * { margin:0; padding:0; box-sizing:border-box; }
        body {
            font-family:var(--font);
            background:var(--bg);
            color:var(--text);
            min-height:100vh;
            -webkit-font-smoothing:antialiased;
            overflow-x:hidden;
        }

        /* ========== 背景装饰 ========== */
        .bg-grid {
            position:fixed; inset:0; pointer-events:none; z-index:0;
            opacity:0.2;
            background-image:
                radial-gradient(rgba(255,255,255,0.04) 1px, transparent 1px);
            background-size:32px 32px;
        }
        .bg-glow {
            position:fixed; inset:0; pointer-events:none; z-index:0;
        }
        .bg-glow::before {
            content:'';
            position:absolute;
            width:500px; height:500px;
            background:radial-gradient(circle, rgba(124,111,240,0.06) 0%, transparent 70%);
            top:-120px; right:-100px; border-radius:50%;
        }
        .bg-glow::after {
            content:'';
            position:absolute;
            width:400px; height:400px;
            background:radial-gradient(circle, rgba(61,214,166,0.04) 0%, transparent 70%);
            bottom:-80px; left:-60px; border-radius:50%;
        }

        /* ========== 整体布局：侧边栏 + 主内容区 ========== */
        .admin-layout {
            display:flex; min-height:100vh; position:relative; z-index:1;
        }

        /* ========== 侧边栏 ========== */
        .sidebar {
            width:250px;
            background:rgba(10,8,24,0.94);
            backdrop-filter:blur(30px);
            border-right:1px solid var(--border);
            padding:20px 0;
            flex-shrink:0;
            display:flex; flex-direction:column;
            position:sticky; top:0; height:100vh;
            overflow-y:auto;
        }
        /* 侧边栏logo区域 */
        .sidebar-logo {
            padding:6px 22px 20px;
            border-bottom:1px solid var(--border);
            margin-bottom:8px;
        }
        .sidebar-logo h2 {
            font-size:22px; font-weight:800;
            background:linear-gradient(135deg, #A78BFA, var(--accent));
            -webkit-background-clip:text;
            -webkit-text-fill-color:transparent;
            letter-spacing:-0.4px;
        }
        .sidebar-logo p {
            font-size:11px; color:var(--text-muted); margin-top:2px;
            font-weight:500; letter-spacing:0.3px;
        }

        /* 导航分组 */
        .nav-section { margin-top:10px; }
        .nav-section-title {
            font-size:10px; color:var(--text-muted);
            padding:0 22px 6px;
            text-transform:uppercase; letter-spacing:1px;
            font-weight:650;
        }
        /* 导航项 */
        .nav-item {
            display:flex; align-items:center; gap:10px;
            padding:9px 18px; margin:0 8px;
            border-radius:8px;
            color:var(--text-secondary); text-decoration:none;
            font-size:13px; font-weight:530;
            transition:all 0.18s ease;
            position:relative;
        }
        .nav-item:hover {
            color:var(--text);
            background:rgba(255,255,255,0.04);
        }
        .nav-item.active {
            color:#fff;
            background:rgba(124,111,240,0.12);
            box-shadow:inset 0 0 0 1px rgba(124,111,240,0.15);
        }
        /* 导航项左侧的发光指示条 */
        .nav-item.active::before {
            content:'';
            position:absolute; left:0; top:50%; transform:translateY(-50%);
            width:3px; height:18px;
            border-radius:0 3px 3px 0;
            background:var(--primary);
            box-shadow:0 0 8px var(--primary-glow);
        }
        .nav-item svg { width:16px; height:16px; opacity:0.55; flex-shrink:0; }
        .nav-item.active svg, .nav-item:hover svg { opacity:1; }

        /* 侧边栏底部用户信息 */
        .sidebar-footer {
            margin-top:auto; padding:14px 18px;
            border-top:1px solid var(--border);
        }
        .sidebar-user {
            display:flex; align-items:center; gap:10px;
        }
        .sidebar-user .su-avatar {
            width:30px; height:30px; border-radius:50%;
            object-fit:cover;
            border:2px solid rgba(124,111,240,0.3);
        }
        .sidebar-user .su-avatar-ph {
            width:30px; height:30px; border-radius:50%;
            background:linear-gradient(135deg,var(--primary),#9B8FF0);
            display:flex; align-items:center; justify-content:center;
            color:#fff; font-size:12px; font-weight:700;
        }
        .sidebar-user .su-name {
            font-size:13px; font-weight:600; flex:1;
        }
        .sidebar-user .su-role {
            font-size:10.5px; color:var(--text-muted);
        }

        /* ========== 主内容区域 ========== */
        .main-content {
            flex:1; padding:28px 32px; overflow:auto;
            min-width:0;
        }
        /* 页面头部 */
        .content-header {
            display:flex; justify-content:space-between; align-items:center;
            margin-bottom:26px;
        }
        .content-header h1 {
            font-size:24px; font-weight:750; letter-spacing:-0.4px;
            display:flex; align-items:center; gap:10px;
        }
        .content-header h1 .dot {
            width:8px; height:8px; border-radius:50%;
            background:var(--green);
            box-shadow:0 0 10px rgba(61,214,166,0.5);
        }
        .content-header .btn {
            padding:8px 18px;
            background:rgba(124,111,240,0.1);
            color:var(--primary);
            border:1px solid rgba(124,111,240,0.18);
            border-radius:9px; font-size:13px; font-weight:600;
            cursor:pointer; transition:var(--transition);
            text-decoration:none; display:inline-flex; align-items:center; gap:6px;
        }
        .content-header .btn:hover {
            background:rgba(124,111,240,0.18);
            border-color:rgba(124,111,240,0.3);
        }

        /* ========== 统计卡片网格 ========== */
        .stats-grid {
            display:grid;
            grid-template-columns:repeat(4,1fr);
            gap:14px; margin-bottom:26px;
        }
        .stat-card {
            background:var(--card);
            border:1px solid var(--border);
            border-radius:var(--radius);
            padding:22px;
            display:flex; align-items:center; gap:16px;
            transition:all 0.25s ease;
            position:relative; overflow:hidden;
        }
        /* 卡片顶部发光线条 */
        .stat-card::after {
            content:'';
            position:absolute; top:0; left:20px; right:20px;
            height:1px;
            background:linear-gradient(90deg, transparent, rgba(255,255,255,0.06), transparent);
        }
        .stat-card:hover {
            border-color:rgba(124,111,240,0.2);
            transform:translateY(-2px);
            box-shadow:0 12px 32px rgba(0,0,0,0.3);
        }
        .stat-icon {
            width:48px; height:48px; border-radius:11px;
            display:flex; align-items:center; justify-content:center;
            font-size:19px; flex-shrink:0;
        }
        .stat-icon.articles  { background:rgba(124,111,240,0.12); color:var(--primary); }
        .stat-icon.users     { background:var(--green-dim);            color:var(--green); }
        .stat-icon.comments  { background:rgba(245,200,66,0.12);       color:var(--accent-yellow); }
        .stat-icon.categories{ background:rgba(240,98,160,0.12);       color:var(--accent); }
        .stat-info .stat-num {
            font-size:30px; font-weight:750; letter-spacing:-0.5px; line-height:1;
        }
        .stat-info .stat-label {
            font-size:11.5px; color:var(--text-muted); margin-top:3px;
        }

        /* ========== 区块卡片（表格的容器） ========== */
        .section-card {
            background:var(--card);
            border:1px solid var(--border);
            border-radius:var(--radius);
            padding:24px; margin-bottom:22px;
            position:relative;
        }
        .section-card h3 {
            font-size:15px; font-weight:700;
            margin-bottom:18px; padding-bottom:12px;
            border-bottom:1px solid var(--border);
            letter-spacing:-0.2px;
            display:flex; align-items:center; gap:9px;
        }
        /* 标题左侧的彩色竖条 */
        .section-card h3::before {
            content:'';
            width:3px; height:16px; border-radius:2px;
            background:var(--primary);
            box-shadow:0 0 6px var(--primary-glow);
        }

        /* ========== 数据表格 ========== */
        .data-table {
            width:100%; border-collapse:collapse;
        }
        .data-table th, .data-table td {
            padding:11px 14px; text-align:left; font-size:13px;
        }
        .data-table th {
            color:var(--text-muted); font-weight:600;
            border-bottom:2px solid var(--border);
            font-size:11.5px; text-transform:uppercase;
            letter-spacing:0.5px;
        }
        .data-table td {
            border-bottom:1px solid var(--border);
            color:var(--text-secondary);
        }
        .data-table tbody tr {
            transition:background 0.15s ease;
        }
        .data-table tbody tr:hover td {
            background:rgba(255,255,255,0.015);
        }

        /* 操作按钮 */
        .btn-sm {
            padding:5px 12px; border-radius:7px;
            font-size:11.5px; font-weight:600;
            text-decoration:none; cursor:pointer;
            transition:var(--transition);
            border:none; display:inline-block;
            font-family:var(--font);
        }
        .btn-edit {
            background:rgba(124,111,240,0.1); color:var(--primary);
            border:1px solid rgba(124,111,240,0.15);
        }
        .btn-edit:hover {
            background:rgba(124,111,240,0.2);
            border-color:rgba(124,111,240,0.3);
        }
        .btn-delete {
            background:var(--red-dim); color:var(--red);
            border:1px solid rgba(245,82,110,0.15);
        }
        .btn-delete:hover {
            background:rgba(245,82,110,0.2);
            border-color:rgba(245,82,110,0.3);
        }
        .btn-admin {
            background:var(--green-dim); color:var(--green);
            border:1px solid rgba(61,214,166,0.15);
        }
        .btn-admin:hover {
            background:rgba(61,214,166,0.2);
            border-color:rgba(61,214,166,0.3);
        }

        /* ========== 表单控件 ========== */
        .form-group { margin-bottom:14px; }
        .form-group label {
            display:block; font-size:13px; font-weight:600;
            color:var(--text-secondary); margin-bottom:5px;
        }
        .form-group input, .form-group select, .form-group textarea {
            width:100%; padding:10px 13px;
            border:1.5px solid var(--border);
            border-radius:var(--radius-xs);
            font-size:13.5px; outline:none;
            transition:var(--transition);
            background:var(--surface);
            color:var(--text);
            font-family:var(--font);
        }
        .form-group input:focus, .form-group select:focus, .form-group textarea:focus {
            border-color:rgba(124,111,240,0.4);
            box-shadow:0 0 0 3px rgba(124,111,240,0.08);
        }
        .btn-primary {
            padding:10px 24px;
            background:rgba(124,111,240,0.12);
            color:var(--primary);
            border:1px solid rgba(124,111,240,0.2);
            border-radius:9px;
            font-size:13.5px; font-weight:600;
            cursor:pointer; transition:var(--transition);
        }
        .btn-primary:hover {
            background:rgba(124,111,240,0.22);
        }
        .btn-cancel {
            padding:9px 18px;
            background:rgba(255,255,255,0.04);
            color:var(--text-secondary);
            border:1px solid var(--border);
            border-radius:8px;
            font-size:13px; font-weight:600;
            cursor:pointer; transition:var(--transition);
        }
        .btn-cancel:hover {
            background:rgba(255,255,255,0.08);
        }

        /* ========== 提示消息 ========== */
        .alert {
            padding:12px 16px; border-radius:8px;
            font-size:13px; margin-bottom:16px;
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

        /* ========== 弹窗（模态框） ========== */
        .modal-overlay {
            position:fixed; inset:0;
            background:rgba(0,0,0,0.7);
            backdrop-filter:blur(8px);
            z-index:9999;
            display:none;
            align-items:center; justify-content:center;
        }
        .modal-overlay.show { display:flex; }
        .modal {
            background:var(--surface);
            border:1px solid var(--border);
            border-radius:var(--radius);
            width:90%; max-width:440px; max-height:80vh;
            overflow-y:auto;
            box-shadow:0 24px 80px rgba(0,0,0,0.5);
            animation:modalIn 0.25s cubic-bezier(0.16,1,0.3,1);
        }
        @keyframes modalIn {
            from { opacity:0; transform:scale(0.92) translateY(16px); }
            to   { opacity:1; transform:scale(1) translateY(0); }
        }
        .modal-header {
            display:flex; align-items:center; justify-content:space-between;
            padding:18px 22px 14px;
            border-bottom:1px solid var(--border);
        }
        .modal-header h3 {
            font-size:17px; font-weight:700; letter-spacing:-0.2px;
        }
        .modal-close {
            width:32px; height:32px; border-radius:8px;
            border:none;
            background:rgba(255,255,255,0.05);
            color:var(--text-secondary); font-size:20px;
            cursor:pointer; transition:var(--transition);
            display:flex; align-items:center; justify-content:center;
        }
        .modal-close:hover {
            background:rgba(255,255,255,0.12); color:var(--text);
        }
        .modal-body { padding:14px 22px 22px; }
        .modal-footer {
            display:flex; justify-content:flex-end; gap:10px; margin-top:20px;
        }

        /* ========== 切换账号列表 ========== */
        .switch-user-list { display:flex; flex-direction:column; gap:6px; }
        .switch-user-item {
            display:flex; align-items:center; gap:13px;
            padding:12px 14px; border-radius:10px;
            cursor:pointer;
            transition:all 0.2s ease;
            border:1.5px solid transparent;
            background:rgba(255,255,255,0.02);
        }
        .switch-user-item:hover {
            background:rgba(124,111,240,0.06);
            border-color:rgba(124,111,240,0.15);
            transform:translateX(3px);
        }
        .su-avatar {
            width:42px; height:42px; border-radius:50%;
            object-fit:cover;
            border:2px solid rgba(255,255,255,0.08);
            flex-shrink:0;
        }
        .su-avatar-placeholder {
            width:42px; height:42px; border-radius:50%;
            background:linear-gradient(135deg,var(--primary),#9B8FF0);
            display:flex; align-items:center; justify-content:center;
            color:#fff; font-size:17px; font-weight:700;
            flex-shrink:0;
        }
        .su-info { flex:1; min-width:0; }
        .su-name { font-size:14px; font-weight:600; }
        .su-role { font-size:11.5px; color:var(--text-muted); margin-top:1px; }
        .su-badge {
            display:inline-block; font-size:10.5px;
            padding:2px 8px; border-radius:10px; font-weight:600;
        }
        .su-badge-admin { background:rgba(245,200,66,0.1); color:var(--accent-yellow); }
        .su-badge-user  { background:rgba(124,111,240,0.1); color:var(--primary); }
        .modal-loading, .modal-empty {
            text-align:center; padding:28px;
            color:var(--text-muted); font-size:14px;
        }

        /* ========== 响应式：小屏幕适配 ========== */
        @media (max-width:900px) {
            .sidebar {
                width:60px; padding:14px 0;
            }
            .sidebar-logo h2, .sidebar-logo p,
            .nav-section-title, .nav-item span,
            .sidebar-footer .su-name, .sidebar-footer .su-role {
                display:none;
            }
            .nav-item {
                padding:12px; justify-content:center;
            }
            .nav-item.active::before { display:none; }
            .nav-item.active {
                border-left:3px solid var(--primary);
                box-shadow:inset 0 0 0 1px rgba(124,111,240,0.1);
            }
            .sidebar-logo { padding:0 0 12px; text-align:center; }
            .sidebar-footer { padding:10px 6px; }
            .sidebar-footer .su-avatar,
            .sidebar-footer .su-avatar-ph {
                margin:0 auto;
            }
            .stats-grid { grid-template-columns:repeat(2,1fr); }
            .main-content { padding:20px 16px; }
        }
    </style>
</head>
<body>

<%-- 背景装饰层 --%>
<div class="bg-grid"></div>
<div class="bg-glow"></div>

<%-- 整体布局容器 --%>
<div class="admin-layout">

    <%-- ========== 左侧侧边栏 ========== --%>
    <aside class="sidebar">
        <div class="sidebar-logo">
            <h2>Blog</h2>
            <p>管理控制台</p>
        </div>

        <%-- 概览导航 --%>
        <div class="nav-section">
            <div class="nav-section-title">概览</div>
            <a href="${pageContext.request.contextPath}/admin" class="nav-item active"
               onclick="showSection('dashboard', this); return false;">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <rect x="3" y="3" width="7" height="7" rx="1"/>
                    <rect x="14" y="3" width="7" height="7" rx="1"/>
                    <rect x="3" y="14" width="7" height="7" rx="1"/>
                    <rect x="14" y="14" width="7" height="7" rx="1"/>
                </svg>
                <span>总览统计</span>
            </a>
        </div>

        <%-- 内容管理导航 --%>
        <div class="nav-section">
            <div class="nav-section-title">内容管理</div>
            <a href="javascript:void(0)" class="nav-item" onclick="showSection('articles', this)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
                    <polyline points="14 2 14 8 20 8"/>
                    <line x1="16" y1="13" x2="8" y2="13"/>
                    <line x1="16" y1="17" x2="8" y2="17"/>
                </svg>
                <span>文章管理</span>
            </a>
            <a href="javascript:void(0)" class="nav-item" onclick="showSection('categories', this)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/>
                </svg>
                <span>分类管理</span>
            </a>
            <a href="javascript:void(0)" class="nav-item" onclick="showSection('comments', this)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>
                </svg>
                <span>评论管理</span>
            </a>
        </div>

        <%-- 用户管理导航 --%>
        <div class="nav-section">
            <div class="nav-section-title">用户管理</div>
            <a href="javascript:void(0)" class="nav-item" onclick="showSection('users', this)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
                    <circle cx="9" cy="7" r="4"/>
                    <path d="M23 21v-2a4 4 0 0 0-3-3.87"/>
                    <path d="M16 3.13a4 4 0 0 1 0 7.75"/>
                </svg>
                <span>用户列表</span>
            </a>
        </div>

        <%-- 系统导航 --%>
        <div class="nav-section">
            <div class="nav-section-title">系统</div>
            <a href="${pageContext.request.contextPath}/index" class="nav-item">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V9z"/>
                    <polyline points="9 22 9 12 15 12 15 22"/>
                </svg>
                <span>返回首页</span>
            </a>
        </div>

        <%-- 账号操作导航 --%>
        <div class="nav-section">
            <div class="nav-section-title">账号</div>
            <a href="javascript:void(0)" class="nav-item" onclick="openSwitchModal()" style="color:var(--accent-yellow);">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/>
                    <circle cx="8.5" cy="7" r="4"/>
                    <line x1="20" y1="8" x2="20" y2="14"/>
                    <line x1="23" y1="11" x2="17" y2="11"/>
                </svg>
                <span>切换账号</span>
            </a>
            <a href="${pageContext.request.contextPath}/logout" class="nav-item" style="color:var(--red);">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/>
                    <polyline points="16 17 21 12 16 7"/>
                    <line x1="21" y1="12" x2="9" y2="12"/>
                </svg>
                <span>退出登录</span>
            </a>
        </div>

        <%-- 侧边栏底部：当前登录用户 --%>
        <div class="sidebar-footer">
            <div class="sidebar-user">
                <c:choose>
                    <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                        <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}"
                             class="su-avatar" alt="">
                    </c:when>
                    <c:otherwise>
                        <div class="su-avatar-ph">
                            ${fn:substring(sessionScope.loginUser.username, 0, 1)}
                        </div>
                    </c:otherwise>
                </c:choose>
                <div>
                    <div class="su-name">${sessionScope.loginUser.username}</div>
                    <div class="su-role">
                        ${sessionScope.loginUser.superAdmin ? '超级管理员' : (sessionScope.loginUser.admin ? '管理员' : '用户')}
                    </div>
                </div>
            </div>
        </div>
    </aside>

    <%-- ========== 右侧主内容区 ========== --%>
    <main class="main-content">

        <%-- ===== 仪表盘 Tab ===== --%>
        <div id="dashboard" class="section-content">
            <div class="content-header">
                <h1><span class="dot"></span>欢迎回来，${sessionScope.loginUser.username}</h1>
            </div>

            <%-- 四个统计卡片 --%>
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-icon articles">&#9998;</div>
                    <div class="stat-info">
                        <div class="stat-num">${articleCount}</div>
                        <div class="stat-label">文章总数</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon users">&#128101;</div>
                    <div class="stat-info">
                        <div class="stat-num">${userCount}</div>
                        <div class="stat-label">用户总数</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon comments">&#128488;</div>
                    <div class="stat-info">
                        <div class="stat-num">${commentCount}</div>
                        <div class="stat-label">评论总数</div>
                    </div>
                </div>
                <div class="stat-card">
                    <div class="stat-icon categories">&#128451;</div>
                    <div class="stat-info">
                        <div class="stat-num">${categoryCount}</div>
                        <div class="stat-label">分类总数</div>
                    </div>
                </div>
            </div>

            <%-- 最新文章列表（仅显示前10篇，按发布时间倒序） --%>
            <div class="section-card">
                <h3>最新文章（最近10篇）</h3>
                <table class="data-table">
                    <thead>
                        <tr>
                            <th>#</th>
                            <th>标题</th>
                            <th>作者</th>
                            <th>分类</th>
                            <th>阅读量</th>
                            <th>发布时间</th>
                            <th>操作</th>
                        </tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${recentArticles}" var="article" varStatus="loop">
                            <tr>
                                <td style="color:var(--text-muted);">${loop.index + 1}</td>
                                <td style="color:var(--text);font-weight:500;">
                                    ${article.title}
                                </td>
                                <td>${article.authorName}</td>
                                <td>
                                    <c:if test="${not empty article.categoryName}">
                                        <span style="display:inline-block;padding:2px 8px;border-radius:5px;font-size:11px;background:rgba(124,111,240,0.1);color:var(--primary);">
                                            ${article.categoryName}
                                        </span>
                                    </c:if>
                                    <c:if test="${empty article.categoryName}">
                                        <span style="color:var(--text-muted);">未分类</span>
                                    </c:if>
                                </td>
                                <td>${article.readCount}</td>
                                <td style="font-size:12px;color:var(--text-muted);">${article.createdAt}</td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/article?id=${article.id}"
                                       class="btn-sm btn-edit">查看</a>
                                    <a href="${pageContext.request.contextPath}/updateArticle?id=${article.id}"
                                       class="btn-sm btn-edit">编辑</a>
                                </td>
                            </tr>
                        </c:forEach>
                        <%-- 如果没有任何文章，显示空提示 --%>
                        <c:if test="${empty recentArticles}">
                            <tr>
                                <td colspan="7" style="text-align:center;padding:32px;color:var(--text-muted);">
                                    暂无文章数据
                                </td>
                            </tr>
                        </c:if>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- ===== 文章管理 Tab ===== --%>
        <div id="articles" class="section-content" style="display:none;">
            <div class="content-header">
                <h1><span class="dot"></span>文章管理</h1>
                <a href="${pageContext.request.contextPath}/publish" class="btn">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
                    发布文章
                </a>
            </div>
            <div class="section-card">
                <table class="data-table">
                    <thead>
                        <tr><th>标题</th><th>作者</th><th>分类</th><th>阅读</th><th>点赞</th><th>评论</th><th>发布时间</th><th>操作</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${allArticles}" var="article">
                            <tr>
                                <td style="color:var(--text);font-weight:500;">${article.title}</td>
                                <td>${article.authorName}</td>
                                <td>${article.categoryName != null ? article.categoryName : '-'}</td>
                                <td>${article.readCount}</td>
                                <td>${article.likeCount}</td>
                                <td>${article.commentCount}</td>
                                <td style="font-size:12px;color:var(--text-muted);">${article.createdAt}</td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="btn-sm btn-edit">查看</a>
                                    <a href="${pageContext.request.contextPath}/updateArticle?id=${article.id}" class="btn-sm btn-edit">编辑</a>
                                    <a href="${pageContext.request.contextPath}/deleteArticle?id=${article.id}" class="btn-sm btn-delete" onclick="return confirm('确定删除这篇文章吗？此操作不可恢复！')">删除</a>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- ===== 分类管理 Tab ===== --%>
        <div id="categories" class="section-content" style="display:none;">
            <div class="content-header">
                <h1><span class="dot"></span>分类管理</h1>
                <button class="btn" onclick="showAddCategoryModal()">
                    <svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
                    添加分类
                </button>
            </div>
            <div class="section-card">
                <table class="data-table">
                    <thead>
                        <tr><th>分类名称</th><th>文章数量</th><th>操作</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${categories}" var="cat">
                            <tr>
                                <td style="color:var(--text);font-weight:500;">${cat.name}</td>
                                <td>${cat.articleCount != null ? cat.articleCount : 0}</td>
                                <td>
                                    <button class="btn-sm btn-edit" onclick="editCategory(${cat.id}, '${cat.name}')">编辑</button>
                                    <a href="${pageContext.request.contextPath}/deleteCategory?id=${cat.id}" class="btn-sm btn-delete" onclick="return confirm('确定删除该分类？')">删除</a>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- ===== 评论管理 Tab ===== --%>
        <div id="comments" class="section-content" style="display:none;">
            <div class="content-header">
                <h1><span class="dot"></span>评论管理</h1>
            </div>
            <div class="section-card">
                <table class="data-table">
                    <thead>
                        <tr><th>所属文章</th><th>评论者</th><th>内容</th><th>时间</th><th>操作</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${allComments}" var="c">
                            <tr>
                                <td style="color:var(--text);font-weight:500;">${c.articleTitle}</td>
                                <td>${c.username}</td>
                                <td>${fn:substring(c.content, 0, 30)}${fn:length(c.content) > 30 ? '...' : ''}</td>
                                <td style="font-size:12px;color:var(--text-muted);">${c.commentTime}</td>
                                <td>
                                    <a href="${pageContext.request.contextPath}/deleteComment?id=${c.id}&articleId=${c.articleId}"
                                       class="btn-sm btn-delete"
                                       onclick="return confirm('确定删除这条评论？')">删除</a>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>

        <%-- ===== 用户管理 Tab ===== --%>
        <div id="users" class="section-content" style="display:none;">
            <div class="content-header">
                <h1><span class="dot"></span>用户管理</h1>
            </div>
            <div class="section-card">
                <table class="data-table">
                    <thead>
                        <tr><th>用户名</th><th>邮箱</th><th>角色</th><th>注册时间</th><th>操作</th></tr>
                    </thead>
                    <tbody>
                        <c:forEach items="${users}" var="user">
                            <tr>
                                <td style="color:var(--text);font-weight:500;">${user.username}</td>
                                <td>${user.email != null ? user.email : '未设置'}</td>
                                <td>
                                    <c:choose>
                                        <c:when test="${user.superAdmin}">
                                            <span style="color:var(--accent-yellow);font-weight:600;">超级管理员</span>
                                        </c:when>
                                        <c:when test="${user.admin}">
                                            <span style="color:var(--primary);font-weight:600;">管理员</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span style="color:var(--text-secondary);">普通用户</span>
                                        </c:otherwise>
                                    </c:choose>
                                </td>
                                <td style="font-size:12px;color:var(--text-muted);">${user.createdAt}</td>
                                <td>
                                    <%-- 只有超级管理员才能操作其他用户 --%>
                                    <c:if test="${sessionScope.loginUser.superAdmin && user.id != sessionScope.loginUser.id}">
                                        <button class="btn-sm ${user.admin ? 'btn-admin' : 'btn-edit'}"
                                                onclick="toggleAdmin(${user.id}, ${user.admin})">
                                            ${user.admin ? '取消管理员' : '设为管理员'}
                                        </button>
                                        <a href="${pageContext.request.contextPath}/admin/deleteUser?id=${user.id}"
                                           class="btn-sm btn-delete"
                                           onclick="return confirm('确定删除该用户？所有相关数据也会被删除！')">删除</a>
                                    </c:if>
                                    <%-- 不能操作自己 --%>
                                    <c:if test="${!sessionScope.loginUser.superAdmin || user.id == sessionScope.loginUser.id}">
                                        <span style="color:var(--text-muted);font-size:12px;">
                                            ${user.id == sessionScope.loginUser.id ? '当前账号' : '无权限'}
                                        </span>
                                    </c:if>
                                </td>
                            </tr>
                        </c:forEach>
                    </tbody>
                </table>
            </div>
        </div>
    </main>
</div>

<%-- ========== 切换账号弹窗 ========== --%>
<div class="modal-overlay" id="switchModal" onclick="if(event.target===this)closeSwitchModal()">
    <div class="modal">
        <div class="modal-header">
            <h3>切换账号</h3>
            <button class="modal-close" onclick="closeSwitchModal()">&times;</button>
        </div>
        <div class="modal-body">
            <div class="modal-loading" id="switchLoading">加载中...</div>
            <div class="switch-user-list" id="switchUserList" style="display:none;"></div>
            <div class="modal-empty" id="switchEmpty" style="display:none;">暂无可切换的账号</div>
        </div>
    </div>
</div>

<%-- ========== 分类编辑弹窗 ========== --%>
<div class="modal-overlay" id="categoryModal">
    <div class="modal">
        <div class="modal-header">
            <h3 id="modalTitle">添加分类</h3>
            <button class="modal-close" onclick="closeCategoryModal()">&times;</button>
        </div>
        <div class="modal-body">
            <form id="categoryForm" action="${pageContext.request.contextPath}/admin/category" method="post">
                <input type="hidden" id="categoryId" name="id">
                <div class="form-group">
                    <label>分类名称</label>
                    <input type="text" id="categoryName" name="name" required
                           placeholder="请输入分类名称" autocomplete="off">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-cancel" onclick="closeCategoryModal()">取消</button>
                    <button type="submit" class="btn-primary">保存</button>
                </div>
            </form>
        </div>
    </div>
</div>

<script>
/*
 * ========== 前端交互逻辑 ==========
 * 下面这些函数负责页面内的Tab切换、弹窗、AJAX请求等
 */

/*
 * 切换侧边栏的Tab页
 * id    -> 要显示的内容区块ID
 * el    -> 被点击的导航项元素
 */
function showSection(id, el) {
    // 移除所有导航项的高亮
    document.querySelectorAll('.nav-item').forEach(function(n) {
        n.classList.remove('active');
    });
    // 隐藏所有内容区块
    document.querySelectorAll('.section-content').forEach(function(s) {
        s.style.display = 'none';
    });
    // 给当前点击的加上高亮，显示对应的内容
    el.classList.add('active');
    document.getElementById(id).style.display = 'block';
}

/*
 * 切换账号弹窗：打开
 * 通过AJAX从后端获取可切换的用户列表
 */
function openSwitchModal() {
    var modal = document.getElementById('switchModal');
    var list = document.getElementById('switchUserList');
    var loading = document.getElementById('switchLoading');
    var empty = document.getElementById('switchEmpty');

    modal.classList.add('show');
    list.style.display = 'none';
    empty.style.display = 'none';
    loading.style.display = 'block';

    fetch('${pageContext.request.contextPath}/userInfo')
        .then(function(r) { return r.json(); })
        .then(function(users) {
            loading.style.display = 'none';
            list.innerHTML = '';
            if (!users || users.length === 0) {
                empty.style.display = 'block';
                return;
            }
            list.style.display = 'flex';
            users.forEach(function(u) {
                var div = document.createElement('div');
                div.className = 'switch-user-item';
                div.onclick = function() { switchToUser(u.id); };

                // 头像HTML
                var avatarHtml = u.avatarPath
                    ? '<img src="${pageContext.request.contextPath}/showImage?path='
                      + encodeURIComponent(u.avatarPath) + '" class="su-avatar" alt="">'
                    : '<div class="su-avatar-placeholder">'
                      + u.username.charAt(0).toUpperCase() + '</div>';

                // 角色标签
                var roleBadge = u.role === 'admin'
                    ? '<span class="su-badge su-badge-admin">管理员</span>'
                    : '<span class="su-badge su-badge-user">用户</span>';

                div.innerHTML = avatarHtml
                    + '<div class="su-info"><div class="su-name">' + u.username
                    + '</div><div class="su-role">' + roleBadge + '</div></div>';
                list.appendChild(div);
            });
        })
        .catch(function() {
            loading.style.display = 'none';
            empty.style.display = 'block';
        });
}

/* 关闭切换账号弹窗 */
function closeSwitchModal() {
    document.getElementById('switchModal').classList.remove('show');
}

/*
 * 执行账号切换
 * 创建一个隐藏表单提交到后端
 */
function switchToUser(userId) {
    var form = document.createElement('form');
    form.method = 'POST';
    form.action = '${pageContext.request.contextPath}/switchAccount';
    var input = document.createElement('input');
    input.type = 'hidden';
    input.name = 'userId';
    input.value = userId;
    form.appendChild(input);
    document.body.appendChild(form);
    form.submit();
}

/* 分类弹窗：新增模式 */
function showAddCategoryModal() {
    document.getElementById('modalTitle').textContent = '添加分类';
    document.getElementById('categoryId').value = '';
    document.getElementById('categoryName').value = '';
    document.getElementById('categoryModal').classList.add('show');
}

/* 分类弹窗：编辑模式 */
function editCategory(id, name) {
    document.getElementById('modalTitle').textContent = '编辑分类';
    document.getElementById('categoryId').value = id;
    document.getElementById('categoryName').value = name;
    document.getElementById('categoryModal').classList.add('show');
}

/* 关闭分类弹窗 */
function closeCategoryModal() {
    document.getElementById('categoryModal').classList.remove('show');
}

/*
 * 切换用户的管理员权限
 * 通过AJAX提交，成功后刷新页面
 */
function toggleAdmin(userId, isAdmin) {
    if (!confirm('确定要' + (isAdmin ? '取消' : '授予') + '该用户的管理员权限吗？')) {
        return;
    }
    fetch('${pageContext.request.contextPath}/admin/toggleAdmin', {
        method: 'POST',
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: 'userId=' + userId + '&isAdmin=' + isAdmin
    }).then(function() {
        window.location.reload();
    });
}
</script>

</body>
</html>
