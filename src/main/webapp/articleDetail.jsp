<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>${article.title} — Blog</title>
<style>
:root {
    --bg:#06050F; --surface:#0D0B1B; --card:rgba(255,255,255,0.025);
    --card-border:rgba(255,255,255,0.06); --card-hover:rgba(255,255,255,0.05);
    --text:#EDECF2; --text-secondary:#9898B0; --text-muted:#5E5E78;
    --primary:#7C6FF0; --primary-light:#9B8FF0; --accent:#F062A0;
    --accent-yellow:#F5C842; --green:#3DD6A6; --red:#F5526E;
    --radius:18px; --radius-sm:13px; --radius-xs:9px;
    --transition:0.22s cubic-bezier(0.16,1,0.3,1);
    --font:'Inter','SF Pro Display','PingFang SC','Microsoft YaHei',system-ui,-apple-system,sans-serif;
}
*{margin:0;padding:0;box-sizing:border-box}
body{font-family:var(--font);background:var(--bg);color:var(--text);line-height:1.7;-webkit-font-smoothing:antialiased}

/* Reading progress */
.reading-progress{position:fixed;top:0;left:0;height:3px;background:linear-gradient(90deg,var(--primary),var(--accent));z-index:9999;transition:width 0.15s ease;border-radius:0 2px 2px 0}

/* BG */
.bg-grid{position:fixed;inset:0;pointer-events:none;z-index:0;opacity:0.22;background-image:radial-gradient(rgba(255,255,255,0.04) 1px,transparent 1px);background-size:34px 34px}
.bg-glow{position:fixed;inset:0;pointer-events:none;z-index:0}
.bg-glow::before{content:'';position:absolute;width:700px;height:700px;background:radial-gradient(circle,rgba(124,111,240,0.08) 0%,transparent 70%);top:-250px;left:-200px;border-radius:50%}
.bg-glow::after{content:'';position:absolute;width:500px;height:500px;background:radial-gradient(circle,rgba(240,98,160,0.05) 0%,transparent 70%);bottom:-180px;right:-120px;border-radius:50%}

/* Premium Navbar */
.navbar{position:sticky;top:0;z-index:100;background:rgba(6,5,15,0.78);backdrop-filter:blur(32px) saturate(200%);-webkit-backdrop-filter:blur(32px) saturate(200%);border-bottom:1px solid transparent;background-image:linear-gradient(rgba(6,5,15,0.78),rgba(6,5,15,0.78)),linear-gradient(90deg,rgba(124,111,240,0.2),rgba(240,98,160,0.15),rgba(124,111,240,0.2));background-origin:border-box;background-clip:padding-box,border-box}
.navbar-inner{max-width:1280px;margin:0 auto;display:flex;align-items:center;height:64px;padding:0 24px;gap:4px}
.nav-brand{display:flex;align-items:center;gap:10px;text-decoration:none;margin-right:32px}
.nav-brand-icon{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,var(--primary),var(--primary-light));display:flex;align-items:center;justify-content:center;color:#fff;font-size:17px;font-weight:800;box-shadow:0 4px 20px rgba(124,111,240,0.25)}
.nav-brand-text{font-size:18px;font-weight:750;color:var(--text);letter-spacing:-0.4px}
.nav-link{display:inline-flex;align-items:center;gap:6px;padding:8px 16px;border-radius:10px;color:var(--text-secondary);text-decoration:none;font-size:13.5px;font-weight:530;transition:all 0.2s ease;position:relative}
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

.container{max-width:880px;margin:0 auto;padding:32px 24px 48px;position:relative;z-index:1}

.article-card{background:var(--card);border:1px solid var(--card-border);border-radius:var(--radius);padding:40px;margin-bottom:22px;position:relative;overflow:hidden}
.article-card::before{content:'';position:absolute;top:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,rgba(124,111,240,0.2),transparent)}
.article-card h1{font-size:30px;margin-bottom:18px;line-height:1.4;letter-spacing:-0.5px;font-weight:750}
.article-meta{display:flex;flex-wrap:wrap;gap:16px;font-size:13.5px;color:var(--text-secondary);padding-bottom:22px;border-bottom:1px solid var(--card-border);margin-bottom:28px;align-items:center}
.article-meta .meta-dot{width:3px;height:3px;border-radius:50%;background:var(--text-muted)}
.article-body{font-size:15.5px;line-height:2;color:var(--text);word-break:break-word}
.article-body img{max-width:100%;border-radius:var(--radius-sm);margin:12px 0}
.article-images{margin:18px 0}
.article-images img{max-width:100%;border-radius:var(--radius-sm);margin:6px 0}

/* Action bar */
.actions-bar{display:flex;gap:12px;margin-top:32px;padding-top:22px;border-top:1px solid var(--card-border);flex-wrap:wrap;align-items:center}
.act-btn{padding:10px 22px;border-radius:24px;text-decoration:none;font-size:13.5px;font-weight:600;transition:all 0.25s ease;display:inline-flex;align-items:center;gap:7px;border:1.5px solid transparent;background:var(--surface);cursor:pointer;font-family:var(--font)}
.act-like{color:var(--red);border-color:rgba(245,82,110,0.25)}
.act-like:hover{background:rgba(245,82,110,0.08);border-color:rgba(245,82,110,0.4)}
.act-like.active{background:var(--red);color:#fff;border-color:var(--red);box-shadow:0 4px 16px rgba(245,82,110,0.2)}
.act-fav{color:var(--accent-yellow);border-color:rgba(245,200,66,0.25)}
.act-fav:hover{background:rgba(245,200,66,0.08);border-color:rgba(245,200,66,0.4)}
.act-fav.active{background:var(--accent-yellow);color:#1a1530;border-color:var(--accent-yellow);box-shadow:0 4px 16px rgba(245,200,66,0.2)}
.act-share{color:var(--green);border-color:rgba(61,214,166,0.25);cursor:pointer}
.act-share:hover{background:rgba(61,214,166,0.08)}
.act-edit{color:var(--primary-light);border-color:rgba(124,111,240,0.25)}
.act-edit:hover{background:rgba(124,111,240,0.08)}
.act-delete{color:var(--red);border-color:rgba(245,82,110,0.25)}
.act-delete:hover{background:rgba(245,82,110,0.08)}
.act-btn:hover{transform:translateY(-2px)}
.act-btn:active{transform:translateY(0)}
.act-btn svg{width:16px;height:16px}
.act-btn .count-num{font-weight:700;margin-left:2px}

/* Comments */
.comment-section{background:var(--card);border:1px solid var(--card-border);border-radius:var(--radius);padding:32px;position:relative}
.comment-section::before{content:'';position:absolute;top:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,rgba(124,111,240,0.15),transparent)}
.comment-section h3{font-size:17px;font-weight:700;margin-bottom:22px;display:flex;align-items:center;gap:10px;letter-spacing:-0.2px}
.comment-section h3::before{content:'';width:3px;height:18px;border-radius:2px;background:var(--primary)}
.comment-form{margin-bottom:28px}
.comment-form textarea{width:100%;padding:14px 16px;border:1.5px solid var(--card-border);border-radius:var(--radius-sm);font-size:14px;resize:vertical;min-height:90px;font-family:inherit;outline:none;transition:all 0.2s ease;background:rgba(255,255,255,0.02);color:var(--text)}
.comment-form textarea:focus{border-color:rgba(124,111,240,0.4);box-shadow:0 0 0 4px rgba(124,111,240,0.06);background:rgba(255,255,255,0.04)}
.comment-form textarea::placeholder{color:var(--text-muted)}
.comment-form-footer{display:flex;justify-content:space-between;align-items:center;margin-top:10px;gap:10px}
.comment-img-upload{display:inline-flex;align-items:center;gap:7px;padding:9px 16px;border-radius:20px;border:1.5px solid var(--card-border);cursor:pointer;transition:all 0.2s ease;font-size:13px;font-weight:500;color:var(--text-secondary);background:transparent;position:relative}
.comment-img-upload:hover{border-color:var(--primary);color:var(--primary-light);background:rgba(124,111,240,0.06)}
.comment-img-upload.has-file{border-color:var(--primary);color:var(--primary-light);background:rgba(124,111,240,0.1)}
.comment-img-upload input[type="file"]{position:absolute;inset:0;opacity:0;cursor:pointer}
.btn-submit{padding:10px 28px;background:linear-gradient(135deg,var(--primary),var(--primary-light));color:#fff;border:none;border-radius:22px;font-size:14px;font-weight:600;cursor:pointer;transition:all 0.25s ease;font-family:var(--font)}
.btn-submit:hover{transform:translateY(-1px);box-shadow:0 6px 24px rgba(124,111,240,0.35)}
.comment-item{padding:18px 0;border-bottom:1px solid var(--card-border)}
.comment-item:last-child{border-bottom:none}
.comment-header{display:flex;justify-content:space-between;margin-bottom:6px;align-items:center}
.comment-user{font-weight:700;font-size:14px;color:var(--text)}
.comment-time{font-size:12px;color:var(--text-muted)}
.comment-content{font-size:14px;color:var(--text-secondary);line-height:1.7}
.comment-img img{max-width:220px;border-radius:var(--radius-sm);margin-top:10px}
.comment-del{color:var(--red);text-decoration:none;font-size:12px;padding:4px 10px;border-radius:6px;transition:all 0.15s ease}
.comment-del:hover{background:rgba(245,82,110,0.1)}
.login-hint{text-align:center;padding:24px;color:var(--text-secondary)}
.login-hint a{color:var(--primary-light);font-weight:600}

/* Back to top */
.back-to-top{position:fixed;bottom:32px;right:32px;width:44px;height:44px;border-radius:50%;background:rgba(20,17,40,0.9);border:1px solid rgba(255,255,255,0.1);color:var(--text-secondary);cursor:pointer;z-index:99;display:flex;align-items:center;justify-content:center;transition:all 0.3s ease;opacity:0;visibility:hidden;transform:translateY(12px);backdrop-filter:blur(12px)}
.back-to-top.show{opacity:1;visibility:visible;transform:translateY(0)}
.back-to-top:hover{background:rgba(124,111,240,0.2);border-color:rgba(124,111,240,0.3);color:#fff;box-shadow:0 8px 28px rgba(124,111,240,0.2);transform:translateY(-3px)}
.back-to-top svg{width:18px;height:18px}

/* Toast */
.toast-container{position:fixed;top:80px;right:24px;z-index:9999;display:flex;flex-direction:column;gap:8px;pointer-events:none}
.toast{background:rgba(20,17,40,0.96);border:1.5px solid rgba(255,255,255,0.1);border-radius:12px;padding:12px 18px;color:var(--text);font-size:13px;font-weight:530;max-width:320px;box-shadow:0 12px 40px rgba(0,0,0,0.4);animation:toastIn 0.35s cubic-bezier(0.16,1,0.3,1),toastOut 0.3s 2.2s ease forwards;display:flex;align-items:center;gap:10px;pointer-events:auto}
.toast.success{border-color:rgba(61,214,166,0.3)}
.toast.success .toast-icon{color:var(--green)}
.toast.error{border-color:rgba(245,82,110,0.3)}
.toast.error .toast-icon{color:var(--red)}
.toast-icon{flex-shrink:0;font-size:16px}
@keyframes toastIn{from{opacity:0;transform:translateX(30px)}to{opacity:1;transform:translateX(0)}}
@keyframes toastOut{from{opacity:1}to{opacity:0;transform:translateY(-8px)}}

.empty-comments{text-align:center;padding:32px 0;color:var(--text-muted);font-size:13px}

@media(max-width:640px){
    .article-card{padding:24px}
    .article-card h1{font-size:24px}
    .actions-bar{justify-content:center}
    .back-to-top{bottom:20px;right:16px}
    .toast-container{right:12px;left:12px}
    .toast{max-width:100%}
}
</style>
</head>
<body>
<div class="reading-progress" id="readProgress"></div>
<div class="bg-grid"></div><div class="bg-glow"></div>

<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">
            <div class="nav-brand-icon">B</div>
            <span class="nav-brand-text">Blog</span>
        </a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link">← 返回首页</a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link active">首页</a>
        <a href="${pageContext.request.contextPath}/articleList" class="nav-link">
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
                <div class="nav-dropdown">
                    <button class="nav-avatar-btn">
                        <c:choose>
                            <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                                <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="nav-avatar-img" alt="" onerror="var p=this.parentElement;var d=document.createElement('div');d.className='nav-avatar-ph';d.textContent='${fn:substring(sessionScope.loginUser.username,0,1)}';p.replaceChild(d,this)">
                            </c:when>
                            <c:otherwise><div class="nav-avatar-ph">${fn:substring(sessionScope.loginUser.username,0,1)}</div></c:otherwise>
                        </c:choose>
                    </button>
                    <div class="nav-dropdown-content">
                        <div class="nav-dropdown-user">
                            <c:choose>
                                <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                                    <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="nav-avatar-img" alt="" onerror="var p=this.parentElement;var d=document.createElement('div');d.className='nav-avatar-ph';d.textContent='${fn:substring(sessionScope.loginUser.username,0,1)}';p.replaceChild(d,this)">
                                </c:when>
                                <c:otherwise><div class="nav-avatar-ph">${fn:substring(sessionScope.loginUser.username,0,1)}</div></c:otherwise>
                            </c:choose>
                            <div>
                                <div style="font-size:14px;font-weight:600">${sessionScope.loginUser.username}</div>
                                <div style="font-size:11px;color:var(--text-muted)">${not empty sessionScope.loginUser.email?sessionScope.loginUser.email:'未设置邮箱'}</div>
                            </div>
                        </div>
                        <a href="${pageContext.request.contextPath}/profile" class="nav-dropdown-item">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>个人中心
                        </a>
                        <c:if test="${sessionScope.loginUser.admin}">
                            <a href="${pageContext.request.contextPath}/admin" class="nav-dropdown-item">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>管理后台
                            </a>
                        </c:if>
                        <div class="nav-dropdown-divider"></div>
                        <a href="${pageContext.request.contextPath}/logout" class="nav-dropdown-item" style="color:var(--red)">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>退出登录
                        </a>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <a href="${pageContext.request.contextPath}/login.jsp" class="nav-link">登录</a>
                <a href="${pageContext.request.contextPath}/register.jsp" class="btn-write">注册</a>
            </c:otherwise>
        </c:choose>
    </div>
</nav>

<div class="container">
    <div class="article-card">
        <h1><c:out value="${article.title}" /></h1>
        <div class="article-meta">
            <span>作者: <strong>${article.authorName}</strong></span>
            <span class="meta-dot"></span>
            <c:if test="${not empty article.categoryName}"><span>分类: ${article.categoryName}</span><span class="meta-dot"></span></c:if>
            <span><c:out value="${article.createdAt}" /></span>
            <span class="meta-dot"></span>
            <span>阅读 ${article.readCount}</span>
        </div>
        <c:if test="${not empty images}">
            <div class="article-images">
                <c:forEach items="${images}" var="img">
                    <img src="${pageContext.request.contextPath}/showImage?path=${img.imagePath}" alt="" loading="lazy">
                </c:forEach>
            </div>
        </c:if>
        <div class="article-body">${article.content}</div>

        <div class="actions-bar">
            <c:choose>
                <c:when test="${not empty sessionScope.loginUser}">
                    <button class="act-btn act-like ${isLiked?'active':''}" id="btnLike" onclick="toggleLike()">
                        <svg viewBox="0 0 24 24" fill="${isLiked?'currentColor':'none'}" stroke="currentColor" stroke-width="2"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                        <span id="likeText">${isLiked?'已点赞':'点赞'}</span>
                        <span class="count-num" id="likeCount">${article.likeCount}</span>
                    </button>
                    <button class="act-btn act-fav ${isFavorited?'active':''}" id="btnFav" onclick="toggleFav()">
                        <svg viewBox="0 0 24 24" fill="${isFavorited?'currentColor':'none'}" stroke="currentColor" stroke-width="2"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>
                        <span id="favText">${isFavorited?'已收藏':'收藏'}</span>
                    </button>
                    <button class="act-btn act-share" onclick="copyLink()">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M18 2h-3a5 5 0 0 0-5 5v3H7v4h3v8h4v-8h3l1-4h-4V7a1 1 0 0 1 1-1h3z"/></svg>
                        分享
                    </button>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="act-btn act-like">
                        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>
                        点赞 ${article.likeCount}
                    </a>
                    <a href="${pageContext.request.contextPath}/login.jsp" class="act-btn act-fav">收藏</a>
                    <button class="act-btn act-share" onclick="copyLink()">分享</button>
                </c:otherwise>
            </c:choose>
            <c:if test="${not empty sessionScope.loginUser && (sessionScope.loginUser.id eq article.authorId || sessionScope.loginUser.admin)}">
                <a href="${pageContext.request.contextPath}/updateArticle?id=${article.id}" class="act-btn act-edit">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>
                    编辑
                </a>
                <a href="${pageContext.request.contextPath}/deleteArticle?id=${article.id}" class="act-btn act-delete" onclick="return confirm('确定删除?')">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 6h18"/><path d="M19 6v14c0 1-1 2-2 2H7c-1 0-2-1-2-2V6"/><path d="M8 6V4c0-1 1-2 2-2h4c1 0 2 1 2 2v2"/></svg>
                    删除
                </a>
            </c:if>
        </div>
    </div>

    <div class="comment-section">
        <h3>评论 (${commentPageBean.totalCount})</h3>
        <c:choose>
            <c:when test="${not empty sessionScope.loginUser}">
                <form class="comment-form" action="${pageContext.request.contextPath}/comment" method="post" enctype="multipart/form-data">
                    <input type="hidden" name="articleId" value="${article.id}">
                    <textarea name="content" placeholder="写下你的评论..." required></textarea>
                    <div class="comment-form-footer">
                        <label class="comment-img-upload" title="上传图片（可多选）">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                            <span id="commentImgLabel">图片</span>
                            <input type="file" name="commentImage" accept="image/*" multiple onchange="var n=this.files.length;var lbl=document.getElementById('commentImgLabel');lbl.textContent=n>0?'已选'+n+'张':'图片';this.parentElement.classList.toggle('has-file',n>0);">
                        </label>
                        <button type="submit" class="btn-submit">发表评论</button>
                    </div>
                </form>
            </c:when>
            <c:otherwise>
                <div class="login-hint">请先<a href="${pageContext.request.contextPath}/login.jsp">登录</a>后再发表评论</div>
            </c:otherwise>
        </c:choose>

        <c:if test="${empty commentPageBean.list}">
            <div class="empty-comments">暂无评论，来说两句吧</div>
        </c:if>

        <c:forEach items="${commentPageBean.list}" var="c">
            <div class="comment-item">
                <div class="comment-header">
                    <span class="comment-user"><c:out value="${c.username}" /></span>
                    <span class="comment-time"><c:out value="${c.commentTime}" /></span>
                </div>
                <div class="comment-content"><c:out value="${c.content}" escapeXml="true" /></div>
                <%-- 显示评论配图：优先显示新上传的多张配图，兼容旧的单张 imagePath --%>
                <c:if test="${not empty c.commentImages}">
                    <div class="comment-img">
                        <c:forEach var="ci" items="${c.commentImages}">
                            <img src="${pageContext.request.contextPath}/showImage?path=${ci.imagePath}" alt="" loading="lazy" style="max-width:200px;border-radius:8px;margin:4px 4px 0 0;">
                        </c:forEach>
                    </div>
                </c:if>
                <c:if test="${empty c.commentImages && not empty c.imagePath}">
                    <div class="comment-img">
                        <img src="${pageContext.request.contextPath}/showImage?path=${c.imagePath}" alt="" loading="lazy">
                    </div>
                </c:if>
                <c:if test="${not empty sessionScope.loginUser && (sessionScope.loginUser.id eq c.userId || sessionScope.loginUser.admin)}">
                    <a href="${pageContext.request.contextPath}/deleteComment?id=${c.id}&articleId=${article.id}" class="comment-del" onclick="return confirm('确定删除?')">删除</a>
                </c:if>
            </div>
        </c:forEach>

        <%
            request.setAttribute("pageBean", request.getAttribute("commentPageBean"));
            request.setAttribute("_pgParam", "commentPage");
        %>
        <%@ include file="pagination.jspf" %>
    </div>
</div>

<button class="back-to-top" id="backTop" onclick="window.scrollTo({top:0,behavior:'smooth'})" title="回到顶部">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="18 15 12 9 6 15"/></svg>
</button>

<div class="toast-container" id="toastContainer"></div>

<script>
// Reading progress
(function(){
    var bar=document.getElementById('readProgress');
    window.addEventListener('scroll',function(){
        var h=document.documentElement.scrollHeight-window.innerHeight;
        bar.style.width=(h>0?Math.min(100,Math.round(window.scrollY/h*100)):0)+'%';
    });
})();

// Back to top
(function(){
    var btn=document.getElementById('backTop');
    window.addEventListener('scroll',function(){
        btn.classList.toggle('show',window.scrollY>500);
    });
})();

// Toast system
function showToast(msg,type){
    var c=document.getElementById('toastContainer');
    var t=document.createElement('div');
    t.className='toast '+(type||'success');
    var icons={success:'✓',error:'✗',info:'i'};
    t.innerHTML='<span class="toast-icon">'+(icons[type]||icons.success)+'</span>'+msg;
    c.appendChild(t);
    setTimeout(function(){if(t.parentNode)t.parentNode.removeChild(t)},2600);
}

// AJAX Like
var liked=${isLiked?'true':'false'};
function toggleLike(){
    var btn=document.getElementById('btnLike');
    var action=liked?'unlike':'like';
    fetch('${pageContext.request.contextPath}/like?ajax=true&id=${article.id}&action='+action)
    .then(function(r){return r.json()})
    .then(function(d){
        if(d.ok){
            liked=d.liked;
            var svg=btn.querySelector('svg');
            var txt=document.getElementById('likeText');
            var cnt=document.getElementById('likeCount');
            if(liked){
                btn.classList.add('active');svg.setAttribute('fill','currentColor');
                txt.textContent='已点赞';
            }else{
                btn.classList.remove('active');svg.setAttribute('fill','none');
                txt.textContent='点赞';
            }
            cnt.textContent=d.likeCount;
            showToast(liked?'点赞成功':'已取消点赞','success');
        }else{showToast(d.error||'操作失败','error')}
    }).catch(function(){showToast('网络错误','error')});
}

// AJAX Favorite
var favorited=${isFavorited?'true':'false'};
function toggleFav(){
    var btn=document.getElementById('btnFav');
    var action=favorited?'remove':'add';
    fetch('${pageContext.request.contextPath}/favorite?ajax=true&id=${article.id}&action='+action)
    .then(function(r){return r.json()})
    .then(function(d){
        if(d.ok){
            favorited=d.favorited;
            var svg=btn.querySelector('svg');
            var txt=document.getElementById('favText');
            if(favorited){
                btn.classList.add('active');svg.setAttribute('fill','currentColor');
                txt.textContent='已收藏';
            }else{
                btn.classList.remove('active');svg.setAttribute('fill','none');
                txt.textContent='收藏';
            }
            showToast(favorited?'收藏成功':'已取消收藏','success');
        }else{showToast(d.error||'操作失败','error')}
    }).catch(function(){showToast('网络错误','error')});
}

function copyLink(){
    var u=window.location.href;
    if(navigator.clipboard){navigator.clipboard.writeText(u).then(function(){showToast('链接已复制到剪贴板','info')})}
    else{
        var t=document.createElement('textarea');t.value=u;document.body.appendChild(t);t.select();
        document.execCommand('copy');document.body.removeChild(t);showToast('链接已复制','info');
    }
}
</script>
</body>
</html>
