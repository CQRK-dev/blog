<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>
        <c:choose>
            <c:when test="${filterType == 'category'}">${filterName} — 全部文章</c:when>
            <c:when test="${filterType == 'search'}">搜索: ${search} — 全部文章</c:when>
            <c:otherwise>全部文章 — Blog</c:otherwise>
        </c:choose>
    </title>
    <style>
        :root {
            --bg: #06050F;
            --surface: #0D0B1B;
            --card: rgba(255,255,255,0.025);
            --card-border: rgba(255,255,255,0.06);
            --card-hover: rgba(255,255,255,0.05);
            --glass: rgba(13,11,27,0.8);
            --text: #EDECF2;
            --text-secondary: #9898B0;
            --text-muted: #5E5E78;
            --primary: #7C6FF0;
            --primary-light: #9B8FF0;
            --primary-glow: rgba(124,111,240,0.3);
            --accent: #F062A0;
            --accent-yellow: #F5C842;
            --green: #3DD6A6;
            --red: #F5526E;
            --radius: 18px;
            --radius-sm: 13px;
            --radius-xs: 9px;
            --font: 'Inter','SF Pro Display','PingFang SC','Microsoft YaHei',system-ui,-apple-system,sans-serif;
        }
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:var(--font); background:var(--bg); color:var(--text); min-height:100vh; line-height:1.6; -webkit-font-smoothing:antialiased; }

        .bg-grid { position:fixed; inset:0; pointer-events:none; z-index:0; opacity:0.25; background-image:radial-gradient(rgba(255,255,255,0.04) 1px, transparent 1px); background-size:36px 36px; }
        .bg-glow { position:fixed; inset:0; pointer-events:none; z-index:0; }
        .bg-glow::before { content:''; position:absolute; width:700px; height:700px; background:radial-gradient(circle, rgba(124,111,240,0.08) 0%, transparent 70%); top:-250px; left:-200px; border-radius:50%; }
        .bg-glow::after { content:''; position:absolute; width:550px; height:550px; background:radial-gradient(circle, rgba(240,98,160,0.06) 0%, transparent 70%); bottom:-200px; right:-150px; border-radius:50%; }

        /* Premium Navbar */
        .navbar{position:sticky;top:0;z-index:100;background:rgba(6,5,15,0.78);backdrop-filter:blur(32px) saturate(200%);-webkit-backdrop-filter:blur(32px) saturate(200%);border-bottom:1px solid transparent;background-image:linear-gradient(rgba(6,5,15,0.78),rgba(6,5,15,0.78)),linear-gradient(90deg,rgba(124,111,240,0.2),rgba(240,98,160,0.15),rgba(124,111,240,0.2));background-origin:border-box;background-clip:padding-box,border-box}
        .navbar-inner{max-width:1280px;margin:0 auto;display:flex;align-items:center;height:64px;padding:0 24px;gap:4px}
        .nav-brand{display:flex;align-items:center;gap:10px;text-decoration:none;margin-right:32px}
        .nav-brand-icon{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,var(--primary),var(--primary-light));display:flex;align-items:center;justify-content:center;color:#fff;font-size:17px;font-weight:800;box-shadow:0 4px 20px rgba(124,111,240,0.25)}
        .nav-brand-text{font-size:18px;font-weight:750;color:var(--text);letter-spacing:-0.4px}
        .nav-link{display:inline-flex;align-items:center;gap:6px;padding:8px 16px;border-radius:10px;color:var(--text-secondary);text-decoration:none;font-size:13.5px;font-weight:530;transition:all 0.2s ease}
        .nav-link:hover{color:var(--text);background:rgba(255,255,255,0.06)}
        .nav-link.active{color:#fff;background:rgba(124,111,240,0.13)}
        .nav-link svg{width:17px;height:17px;flex-shrink:0;opacity:0.7}
        .nav-link.active svg,.nav-link:hover svg{opacity:1}
        .nav-spacer{flex:1}
        .btn-write{display:inline-flex;align-items:center;gap:6px;padding:9px 20px;border-radius:10px;background:linear-gradient(135deg,rgba(124,111,240,0.2),rgba(124,111,240,0.1));color:var(--primary-light);text-decoration:none;font-size:13px;font-weight:600;transition:all 0.25s ease;border:1px solid rgba(124,111,240,0.15)}
        .btn-write:hover{background:linear-gradient(135deg,rgba(124,111,240,0.3),rgba(124,111,240,0.18));border-color:rgba(124,111,240,0.35);box-shadow:0 4px 20px rgba(124,111,240,0.15);transform:translateY(-1px)}
        .btn-write svg{width:15px;height:15px}
        .nav-avatar-btn{width:36px;height:36px;border-radius:50%;border:none;background:none;cursor:pointer;padding:0;transition:all 0.2s ease}
        .nav-avatar-btn:hover{box-shadow:0 0 0 3px rgba(124,111,240,0.25)}
        .nav-avatar-img{width:36px;height:36px;border-radius:50%;object-fit:cover;border:2px solid rgba(255,255,255,0.12)}
        .nav-avatar-ph{width:36px;height:36px;border-radius:50%;background:linear-gradient(135deg,var(--primary),var(--primary-light));display:flex;align-items:center;justify-content:center;color:#fff;font-size:15px;font-weight:700}
        .nav-dropdown{position:relative;display:inline-flex;align-items:center}
        .nav-dropdown-content{position:absolute;top:calc(100% + 12px);right:0;min-width:220px;background:rgba(20,17,40,0.97);backdrop-filter:blur(40px);border:1px solid rgba(255,255,255,0.08);border-radius:14px;box-shadow:0 20px 60px rgba(0,0,0,0.5);opacity:0;visibility:hidden;transform:translateY(-8px) scale(0.95);transition:all 0.22s cubic-bezier(0.16,1,0.3,1);z-index:101;padding:6px}
        .nav-dropdown:hover .nav-dropdown-content,.nav-dropdown:focus-within .nav-dropdown-content{opacity:1;visibility:visible;transform:translateY(0) scale(1)}
        .nav-dropdown-item{display:flex;align-items:center;gap:10px;padding:10px 14px;border-radius:8px;color:var(--text-secondary);text-decoration:none;font-size:13px;transition:all 0.15s ease}
        .nav-dropdown-item:hover{background:rgba(255,255,255,0.06);color:var(--text)}
        .nav-dropdown-item svg{width:16px;height:16px;flex-shrink:0;opacity:0.6}
        .nav-dropdown-item:hover svg{opacity:1}
        .nav-dropdown-divider{height:1px;background:rgba(255,255,255,0.06);margin:6px 0}
        .nav-dropdown-header{padding:10px 14px 6px;font-size:11px;font-weight:650;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.6px}
        .nav-dropdown-user{padding:10px 14px;border-bottom:1px solid rgba(255,255,255,0.06);display:flex;align-items:center;gap:10px}

        /* Back to top */
        .back-to-top{position:fixed;bottom:32px;right:32px;width:44px;height:44px;border-radius:50%;background:rgba(20,17,40,0.9);border:1px solid rgba(255,255,255,0.1);color:var(--text-secondary);cursor:pointer;z-index:99;display:flex;align-items:center;justify-content:center;transition:all 0.3s ease;opacity:0;visibility:hidden;transform:translateY(12px);backdrop-filter:blur(12px)}
        .back-to-top.show{opacity:1;visibility:visible;transform:translateY(0)}
        .back-to-top:hover{background:rgba(124,111,240,0.2);border-color:rgba(124,111,240,0.3);color:#fff;box-shadow:0 8px 28px rgba(124,111,240,0.2);transform:translateY(-3px)}
        .back-to-top svg{width:18px;height:18px}

        /* Container */
        .container { max-width:1280px; margin:0 auto; padding:28px 24px 48px; position:relative; z-index:1; }

        /* Page header */
        .page-header { margin-bottom:24px; }
        .page-header h1 { font-size:26px; font-weight:750; letter-spacing:-0.5px; }
        .page-header .subtitle { font-size:13px; color:var(--text-secondary); margin-top:6px; display:flex; align-items:center; gap:14px; }

        /* Filter tags */
        .filter-tags { display:flex; flex-wrap:wrap; gap:8px; margin-bottom:20px; }
        .filter-tag { display:inline-flex; align-items:center; gap:5px; padding:6px 16px; border-radius:20px; font-size:12.5px; font-weight:530; text-decoration:none; background:rgba(255,255,255,0.03); color:var(--text-secondary); border:1px solid var(--card-border); transition:all 0.2s ease; }
        .filter-tag:hover { background:rgba(255,255,255,0.06); color:var(--text); border-color:rgba(255,255,255,0.12); }
        .filter-tag.active { background:rgba(124,111,240,0.12); color:var(--primary-light); border-color:rgba(124,111,240,0.25); }
        .filter-tag svg { width:13px; height:13px; opacity:0.6; flex-shrink:0; }

        /* Search bar */
        .search-bar { display:flex; gap:8px; margin-bottom:24px; }
        .search-input { flex:1; max-width:480px; padding:10px 16px; border:1.5px solid var(--card-border); border-radius:12px; background:rgba(255,255,255,0.03); color:var(--text); font-size:13.5px; outline:none; font-family:var(--font); transition:all 0.2s ease; }
        .search-input:focus { border-color:rgba(124,111,240,0.4); box-shadow:0 0 0 3px rgba(124,111,240,0.08); background:rgba(255,255,255,0.05); }
        .search-input::placeholder { color:var(--text-muted); }
        .search-btn { padding:10px 24px; border-radius:12px; border:none; background:rgba(124,111,240,0.12); color:var(--primary-light); font-size:13px; font-weight:600; cursor:pointer; font-family:var(--font); transition:all 0.2s ease; }
        .search-btn:hover { background:rgba(124,111,240,0.22); }

        /* Article grid — fixed 3 columns */
        .article-grid { display:grid; grid-template-columns:repeat(3, 1fr); gap:20px; }
        .article-card { background:var(--card); border:1px solid var(--card-border); border-radius:var(--radius); overflow:hidden; transition:all 0.35s cubic-bezier(0.16,1,0.3,1); text-decoration:none; color:inherit; display:flex; flex-direction:column; position:relative; }
        .article-card::after { content:''; position:absolute; inset:0; border-radius:inherit; opacity:0; transition:opacity 0.35s ease; background:radial-gradient(600px circle at var(--mx,50%) var(--my,50%), rgba(124,111,240,0.08), transparent 40%); pointer-events:none; z-index:1; }
        .article-card:hover::after { opacity:1; }
        .article-card:hover { background:var(--card-hover); border-color:rgba(124,111,240,0.2); transform:translateY(-4px); box-shadow:0 24px 48px rgba(0,0,0,0.35), 0 0 0 1px rgba(124,111,240,0.08); }
        .article-card > * { position:relative; z-index:2; }
        .article-card-img { width:100%; height:180px; object-fit:cover; display:block; background:linear-gradient(135deg, rgba(124,111,240,0.08), rgba(240,98,160,0.04)); }
        .card-img-fallback { width:100%; height:180px; display:flex; align-items:center; justify-content:center; }
        .card-img-fallback svg { transition:all 0.3s ease; }
        .article-card:hover .card-img-fallback svg { opacity:0.25; }
        .article-card-body { padding:18px 20px 20px; flex:1; display:flex; flex-direction:column; }
        .article-card-cat { display:inline-block; padding:3px 10px; border-radius:6px; font-size:11px; font-weight:600; background:rgba(124,111,240,0.1); color:var(--primary-light); margin-bottom:8px; width:fit-content; letter-spacing:0.3px; }
        .article-card-title { font-size:15px; font-weight:650; line-height:1.4; margin-bottom:6px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; letter-spacing:-0.1px; transition:color 0.2s ease; }
        .article-card:hover .article-card-title { color:#fff; }
        .article-card-excerpt { font-size:12.5px; color:var(--text-secondary); line-height:1.55; margin-bottom:12px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; flex:1; }
        .article-card-meta { display:flex; align-items:center; gap:14px; font-size:11.5px; color:var(--text-muted); flex-wrap:wrap; }
        .article-card-meta .am-item { display:flex; align-items:center; gap:4px; }
        .article-card-meta svg { width:13px; height:13px; opacity:0.5; }

        /* Pagination area */
        .pagination-wrapper { margin-top:28px; }

        /* Empty state */
        .empty-state { text-align:center; padding:80px 20px; color:var(--text-muted); }
        .empty-state svg { width:56px; height:56px; opacity:0.12; margin-bottom:16px; }
        .empty-state p { font-size:14px; }
        .empty-state .empty-action { display:inline-block; margin-top:16px; padding:8px 20px; border-radius:20px; font-size:13px; color:var(--primary-light); text-decoration:none; background:rgba(124,111,240,0.08); transition:all 0.2s ease; }
        .empty-state .empty-action:hover { background:rgba(124,111,240,0.15); }

        /* Responsive */
        @media (max-width:1100px) {
            .article-grid { grid-template-columns:repeat(2, 1fr); }
        }
        @media (max-width:680px) {
            .article-grid { grid-template-columns:1fr; }
            .page-header h1 { font-size:22px; }
            .search-input { max-width:100%; }
        }
    </style>
</head>
<body>
<div class="bg-grid"></div>
<div class="bg-glow"></div>

<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">
            <div class="nav-brand-icon">B</div>
            <span class="nav-brand-text">Blog</span>
        </a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link">← 返回首页</a>
        </a>
        <a href="${pageContext.request.contextPath}/articleList" class="nav-link active">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/><line x1="16" y1="13" x2="8" y2="13"/><line x1="16" y1="17" x2="8" y2="17"/></svg>
            全部文章
        </a>
        <c:if test="${not empty sessionScope.loginUser}">
            <a href="${pageContext.request.contextPath}/favorite?action=list" class="nav-link">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>
                收藏
            </a>
        </c:if>
        <div class="nav-spacer"></div>
        <c:choose>
            <c:when test="${not empty sessionScope.loginUser}">
                <a href="${pageContext.request.contextPath}/publish" class="btn-write">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
                    写文章
                </a>
                <div class="nav-dropdown" style="margin-left:4px;">
                    <button class="nav-avatar-btn">
                        <c:choose>
                            <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                                <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="nav-avatar-img" alt="">
                            </c:when>
                            <c:otherwise><div class="nav-avatar-ph">${fn:substring(sessionScope.loginUser.username,0,1)}</div></c:otherwise>
                        </c:choose>
                    </button>
                    <div class="nav-dropdown-content">
                        <div class="nav-dropdown-user">
                            <c:choose>
                                <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                                    <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="nav-avatar-img" alt="">
                                </c:when>
                                <c:otherwise><div class="nav-avatar-ph">${fn:substring(sessionScope.loginUser.username,0,1)}</div></c:otherwise>
                            </c:choose>
                            <div>
                                <div style="font-size:14px;font-weight:600;">${sessionScope.loginUser.username}</div>
                                <div style="font-size:11.5px;color:var(--text-muted);">${not empty sessionScope.loginUser.email ? sessionScope.loginUser.email : '未设置邮箱'}</div>
                            </div>
                        </div>
                        <a href="${pageContext.request.contextPath}/profile" class="nav-dropdown-item">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>个人中心
                        </a>
                        <a href="${pageContext.request.contextPath}/publish" class="nav-dropdown-item">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>写文章
                        </a>
                        <c:if test="${sessionScope.loginUser.admin}">
                            <a href="${pageContext.request.contextPath}/admin" class="nav-dropdown-item">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>管理后台
                            </a>
                        </c:if>
                        <div class="nav-dropdown-divider"></div>
                        <a href="${pageContext.request.contextPath}/logout" class="nav-dropdown-item" style="color:var(--red);">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>退出登录
                        </a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login.jsp" class="nav-link">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M15 3h4a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2h-4"/><polyline points="10 17 15 12 10 7"/><line x1="15" y1="12" x2="3" y2="12"/></svg>
                    登录
                </a>
                <a href="${pageContext.request.contextPath}/register.jsp" class="btn-write">注册</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>
            <c:choose>
                <c:when test="${filterType == 'category'}">${filterName}</c:when>
                <c:when test="${filterType == 'search'}">搜索: "${search}"</c:when>
                <c:otherwise>全部文章</c:otherwise>
            </c:choose>
        </h1>
        <div class="subtitle">
            共 <strong style="color:var(--primary-light);">${pageBean.totalCount}</strong> 篇文章
            <c:if test="${pageBean.totalPage > 1}">
                <span style="color:var(--text-muted);">| 第 ${pageBean.currentPage}/${pageBean.totalPage} 页</span>
            </c:if>
        </div>
    </div>

    <div class="filter-tags">
        <a href="${pageContext.request.contextPath}/articleList" class="filter-tag ${empty filterType ? 'active' : ''}">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg>
            全部
        </a>
        <c:forEach var="cat" items="${categories}">
            <a href="${pageContext.request.contextPath}/articleList?categoryId=${cat.id}" class="filter-tag ${filterType == 'category' && filterValue == cat.id ? 'active' : ''}">${cat.name}</a>
        </c:forEach>
    </div>

    <form class="search-bar" action="${pageContext.request.contextPath}/articleList" method="get">
        <c:if test="${filterType == 'category'}">
            <input type="hidden" name="categoryId" value="${filterValue}">
        </c:if>
        <input type="text" name="search" class="search-input" placeholder="搜索文章标题或内容..." value="${search}">
        <button type="submit" class="search-btn">搜索</button>
    </form>

    <c:choose>
        <c:when test="${not empty pageBean.list}">
            <div class="article-grid">
                <c:forEach var="article" items="${pageBean.list}">
                    <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="article-card">
                        <c:set var="hasImg" value="${not empty articleImages[article.id]}"/>
                        <c:set var="hasCImg" value="${not empty contentImages[article.id]}"/>
                        <c:set var="cSrc" value="${contentImages[article.id]}"/>
                        <c:choose>
                            <c:when test="${hasImg}">
                                <img src="${pageContext.request.contextPath}/showImage?path=${articleImages[article.id]}" class="article-card-img" alt="" loading="lazy" onerror="this.onerror=null;this.style.display='none';this.nextElementSibling.style.display='flex';">
                                <div class="card-img-fallback article-card-img" style="display:none;background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06));">
                                    <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                </div>
                            </c:when>
                            <c:when test="${hasCImg && fn:startsWith(cSrc, 'http')}">
                                <img src="${cSrc}" class="article-card-img" alt="" loading="lazy" referrerpolicy="no-referrer" onerror="this.onerror=null;this.style.display='none';this.nextElementSibling.style.display='flex';">
                                <div class="card-img-fallback article-card-img" style="display:none;background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06));">
                                    <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                </div>
                            </c:when>
                            <c:when test="${hasCImg}">
                                <img src="${pageContext.request.contextPath}/showImage?path=${cSrc}" class="article-card-img" alt="" loading="lazy" onerror="this.onerror=null;this.style.display='none';this.nextElementSibling.style.display='flex';">
                                <div class="card-img-fallback article-card-img" style="display:none;background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06));">
                                    <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                </div>
                            </c:when>
                            <c:otherwise>
                                <div class="card-img-fallback article-card-img" style="background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06));">
                                    <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                </div>
                            </c:otherwise>
                        </c:choose>
                        <div class="article-card-body">
                            <c:if test="${not empty article.categoryName}"><span class="article-card-cat">${article.categoryName}</span></c:if>
                            <h3 class="article-card-title">${article.title}</h3>
                            <p class="article-card-excerpt">
                                <c:set var="plainText" value="${fn:replace(fn:replace(article.content, '<[^>]+>', ''), '&nbsp;', ' ')}" />
                                ${fn:substring(plainText, 0, 120)}<c:if test="${fn:length(plainText) > 120}">...</c:if>
                            </p>
                            <div class="article-card-meta">
                                <span>${article.authorName}</span>
                                <span class="am-item">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>
                                    ${article.readCount}
                                </span>
                                <span class="am-item">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                                    ${article.likeCount}
                                </span>
                                <span class="am-item">
                                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><polyline points="12 6 12 12 16 14"/></svg>
                                    ${fn:substring(article.createdAt.toString(), 0, 10)}
                                </span>
                            </div>
                        </div>
                    </a>
                </c:forEach>
            </div>

            <div class="pagination-wrapper">
                <% request.setAttribute("_pgParam", "page"); %>
                <%@ include file="pagination.jspf" %>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><line x1="9" y1="9" x2="15" y2="15"/><line x1="15" y1="9" x2="9" y2="15"/></svg>
                <p>暂无文章</p>
                <c:if test="${filterType == 'category' || not empty search}">
                    <a href="${pageContext.request.contextPath}/articleList" class="empty-action">查看全部文章</a>
                </c:if>
            </div>
        </c:otherwise>
    </c:choose>
</div>

<button class="back-to-top" id="backTop" onclick="window.scrollTo({top:0,behavior:'smooth'})" title="回到顶部">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="18 15 12 9 6 15"/></svg>
</button>

<script>
(function(){
    var btn=document.getElementById('backTop');
    window.addEventListener('scroll',function(){btn.classList.toggle('show',window.scrollY>500)});
})();
// Card glow follow mouse
(function(){
    document.querySelectorAll('.article-card').forEach(function(card){
        card.addEventListener('mousemove',function(e){
            var r=card.getBoundingClientRect();
            card.style.setProperty('--mx',(e.clientX-r.left)+'px');
            card.style.setProperty('--my',(e.clientY-r.top)+'px');
        });
    });
})();
</script>
</body>
</html>
