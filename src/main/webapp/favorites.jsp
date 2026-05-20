<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>我的收藏 — 博客系统</title>
    <style>
        :root {
            --primary: #6C5CE7;
            --primary-light: #A78BFA;
            --accent: #F472B6;
            --green: #34D399;
            --red: #EF4444;
            --bg: #0F0A1A;
            --surface: #1A1530;
            --card: rgba(255,255,255,0.06);
            --text: #F1F0F5;
            --text-secondary: #A1A1B0;
            --text-muted: #6B6B80;
            --border: rgba(255,255,255,0.08);
            --radius: 16px;
            --radius-sm: 12px;
            --transition: 0.25s cubic-bezier(0.4, 0, 0.2, 1);
        }

        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family: 'Inter','PingFang SC','Microsoft YaHei',system-ui,sans-serif; background:var(--bg); color:var(--text); min-height:100vh; }

        .bg-orbs { position:fixed; inset:0; pointer-events:none; z-index:0; }
        .bg-orbs::before { content:''; position:absolute; width:600px; height:600px; background:radial-gradient(circle,rgba(108,92,231,0.15) 0%,transparent 70%); top:-200px; left:-150px; border-radius:50%; }
        .bg-orbs::after { content:''; position:absolute; width:500px; height:500px; background:radial-gradient(circle,rgba(244,114,182,0.12) 0%,transparent 70%); bottom:-180px; right:-100px; border-radius:50%; }

        .navbar { position:sticky; top:0; z-index:100; background:rgba(15,10,26,0.85); backdrop-filter:blur(20px); border-bottom:1px solid var(--border); padding:0 24px; }
        .navbar-inner { max-width:1260px; margin:0 auto; display:flex; align-items:center; height:60px; gap:8px; }
        .nav-brand { font-size:18px; font-weight:700; color:var(--text); text-decoration:none; letter-spacing:-0.3px; background:linear-gradient(135deg,var(--primary-light),var(--accent)); -webkit-background-clip:text; -webkit-text-fill-color:transparent; margin-right:auto; }
        .nav-link { padding:7px 16px; border-radius:20px; color:var(--text-secondary); text-decoration:none; font-size:13px; font-weight:500; transition:all var(--transition); }
        .nav-link:hover { color:var(--text); background:rgba(255,255,255,0.06); }
        .nav-link.active { color:var(--primary-light); background:rgba(108,92,231,0.12); }

        .container { max-width:1000px; margin:0 auto; padding:28px 24px; position:relative; z-index:1; }

        .page-header { margin-bottom:24px; }
        .page-header h1 { font-size:24px; font-weight:700; }
        .page-header p { font-size:14px; color:var(--text-secondary); margin-top:4px; }

        .article-list { display:grid; grid-template-columns:repeat(auto-fill, minmax(280px,1fr)); gap:16px; }
        .article-card { background:var(--card); border:1px solid var(--border); border-radius:var(--radius); overflow:hidden; transition:var(--transition); }
        .article-card:hover { transform:translateY(-3px); border-color:rgba(108,92,231,0.3); }
        .article-card a { text-decoration:none; color:inherit; }
        .article-card-img { width:100%; height:160px; background:linear-gradient(135deg,rgba(108,92,231,0.2),rgba(167,139,250,0.1)); object-fit:cover; }
        .article-card-body { padding:16px; }
        .article-card-category { display:inline-block; padding:2px 10px; border-radius:10px; font-size:11px; font-weight:600; background:rgba(108,92,231,0.15); color:var(--primary-light); margin-bottom:8px; }
        .article-card-title { font-size:15px; font-weight:700; margin-bottom:8px; line-height:1.4; }
        .article-card-excerpt { font-size:13px; color:var(--text-secondary); line-height:1.5; margin-bottom:12px; display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden; }
        .article-card-meta { display:flex; justify-content:space-between; font-size:12px; color:var(--text-muted); }
        .article-card-actions { display:flex; gap:8px; margin-top:12px; }
        .btn { padding:6px 12px; border-radius:8px; font-size:12px; font-weight:600; text-decoration:none; transition:var(--transition); }
        .btn-remove { background:rgba(239,68,68,0.15); color:var(--red); }
        .btn-remove:hover { background:rgba(239,68,68,0.25); }

        .empty-state { text-align:center; padding:60px 20px; color:var(--text-muted); }
        .empty-state svg { width:64px; height:64px; opacity:0.3; margin-bottom:16px; }

        @media (max-width:600px) {
            .article-list { grid-template-columns:1fr; }
        }
    </style>
</head>
<body>
<div class="bg-orbs"></div>

<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">Blog</a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link">首页</a>
        <a href="${pageContext.request.contextPath}/favorites" class="nav-link active">我的收藏</a>
        <a href="${pageContext.request.contextPath}/profile" class="nav-link">个人中心</a>
        <a href="${pageContext.request.contextPath}/logout" class="nav-link" style="color:var(--text-muted);">退出</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>我的收藏</h1>
        <p>共收藏了 ${fn:length(favorites)} 篇文章</p>
    </div>

    <c:choose>
        <c:when test="${not empty favorites && fn:length(favorites) > 0}">
            <div class="article-list">
                <c:forEach items="${favorites}" var="article">
                    <div class="article-card">
                        <a href="${pageContext.request.contextPath}/article?id=${article.id}">
                            <c:choose>
                                <c:when test="${not empty articleImages[article.id]}">
                                    <img src="${pageContext.request.contextPath}/showImage?path=${articleImages[article.id]}" class="article-card-img" alt="">
                                </c:when>
                                <c:otherwise>
                                    <div class="article-card-img" style="display:flex;align-items:center;justify-content:center;">
                                        <svg width="32" height="32" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.2)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><polyline points="21 15 16 10 5 21"/></svg>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <div class="article-card-body">
                                <c:if test="${not empty article.categoryName}">
                                    <span class="article-card-category">${article.categoryName}</span>
                                </c:if>
                                <h3 class="article-card-title">${article.title}</h3>
                                <p class="article-card-excerpt">${fn:substring(article.content,0,100)}${fn:length(article.content)>100?'...':''}</p>
                                <div class="article-card-meta">
                                    <span>${article.authorName}</span>
                                    <span>${article.createdAt}</span>
                                </div>
                                <div class="article-card-actions">
                                    <a href="${pageContext.request.contextPath}/favorite?id=${article.id}&action=remove" class="btn btn-remove" onclick="return confirm('确定取消收藏?')">取消收藏</a>
                                </div>
                            </div>
                        </a>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="empty-state">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                <p>还没有收藏任何文章</p>
                <a href="${pageContext.request.contextPath}/index" style="display:inline-block;margin-top:12px;padding:10px 24px;background:linear-gradient(135deg,var(--primary),var(--primary-light));color:white;border-radius:20px;font-size:14px;font-weight:600;text-decoration:none;">去浏览文章</a>
            </div>
        </c:otherwise>
    </c:choose>
</div>
</body>
</html>