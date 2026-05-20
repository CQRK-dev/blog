<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Blog — 发现与分享</title>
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
body{font-family:var(--font);background:var(--bg);color:var(--text);min-height:100vh;line-height:1.6;-webkit-font-smoothing:antialiased}

.bg-grid{position:fixed;inset:0;pointer-events:none;z-index:0;opacity:0.22;background-image:radial-gradient(rgba(255,255,255,0.04) 1px,transparent 1px);background-size:36px 36px}
.bg-glow{position:fixed;inset:0;pointer-events:none;z-index:0}
.bg-glow::before{content:'';position:absolute;width:750px;height:750px;background:radial-gradient(circle,rgba(124,111,240,0.09) 0%,transparent 70%);top:-280px;left:-200px;border-radius:50%}
.bg-glow::after{content:'';position:absolute;width:550px;height:550px;background:radial-gradient(circle,rgba(240,98,160,0.06) 0%,transparent 70%);bottom:-220px;right:-150px;border-radius:50%}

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
.nav-search{display:flex;align-items:center;gap:0;background:rgba(255,255,255,0.04);border:1px solid rgba(255,255,255,0.08);border-radius:10px;padding:0 14px;height:38px;transition:all 0.2s ease;margin:0 16px;max-width:300px;width:100%}
.nav-search:focus-within{border-color:rgba(124,111,240,0.5);box-shadow:0 0 0 3px rgba(124,111,240,0.1);background:rgba(255,255,255,0.06)}
.nav-search svg{width:15px;height:15px;color:var(--text-muted);flex-shrink:0}
.nav-search input{flex:1;border:none;background:none;color:var(--text);font-size:13px;outline:none;font-family:var(--font);padding:0 8px}
.nav-search input::placeholder{color:var(--text-muted)}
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

.container{max-width:1280px;margin:0 auto;padding:28px 24px 48px;display:flex;gap:28px;position:relative;z-index:1}
.main-content{flex:1;min-width:0}
.sidebar{width:300px;flex-shrink:0}

/* Hero */
.hero{position:relative;border-radius:var(--radius);padding:36px 40px;margin-bottom:28px;background:linear-gradient(135deg,rgba(124,111,240,0.08),rgba(240,98,160,0.04));border:1px solid rgba(255,255,255,0.06);overflow:hidden}
.hero::after{content:'';position:absolute;top:-60px;right:-60px;width:200px;height:200px;background:radial-gradient(circle,rgba(124,111,240,0.12) 0%,transparent 70%);border-radius:50%;pointer-events:none}
.hero-inner{display:flex;align-items:center;gap:24px;position:relative;z-index:1}
.hero-avatar{width:68px;height:68px;border-radius:50%;object-fit:cover;border:3px solid rgba(124,111,240,0.3);flex-shrink:0}
.hero-avatar-ph{width:68px;height:68px;border-radius:50%;background:linear-gradient(135deg,var(--primary),var(--primary-light));display:flex;align-items:center;justify-content:center;color:#fff;font-size:26px;font-weight:700;flex-shrink:0;box-shadow:0 8px 32px rgba(124,111,240,0.2)}
.hero-info h2{font-size:23px;font-weight:750;letter-spacing:-0.4px;margin-bottom:2px}
.hero-info .hero-email{font-size:13px;color:var(--text-secondary);margin-bottom:8px;display:flex;align-items:center;gap:5px}
.hero-badge{display:inline-block;padding:3px 12px;border-radius:20px;font-size:11px;font-weight:600;background:rgba(124,111,240,0.12);color:var(--primary-light)}
.hero-stats{display:flex;gap:32px;margin-left:auto}
.hero-stat{text-align:center}
.hero-stat-val{font-size:28px;font-weight:750;letter-spacing:-0.5px}
.hero-stat-val.c1{color:var(--primary-light)}
.hero-stat-val.c2{color:var(--accent)}
.hero-stat-val.c3{color:var(--accent-yellow)}
.hero-stat-lbl{font-size:11px;color:var(--text-muted);margin-top:2px}
.guest-hero{text-align:center;padding:56px 24px;background:linear-gradient(135deg,rgba(124,111,240,0.06),rgba(240,98,160,0.03));border:1px solid rgba(255,255,255,0.06);border-radius:var(--radius);margin-bottom:28px;position:relative;overflow:hidden}
.guest-hero::before{content:'';position:absolute;top:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,rgba(124,111,240,0.3),transparent)}
.guest-hero h1{font-size:32px;font-weight:800;letter-spacing:-0.8px;margin-bottom:8px;background:linear-gradient(135deg,#A78BFA,var(--accent));-webkit-background-clip:text;-webkit-text-fill-color:transparent}
.guest-hero p{color:var(--text-secondary);margin-bottom:22px;font-size:15px}

/* Section */
.section-hd{display:flex;align-items:center;justify-content:space-between;margin-bottom:18px}
.section-hd h3{font-size:16px;font-weight:700;display:flex;align-items:center;gap:8px;letter-spacing:-0.2px}
.section-hd h3::before{content:'';width:3px;height:18px;border-radius:2px;background:var(--primary)}
.section-count{font-size:12px;color:var(--text-muted)}
.section-more{font-size:12.5px;color:var(--primary-light);text-decoration:none;font-weight:500;transition:all 0.2s ease;display:inline-flex;align-items:center;gap:4px}
.section-more:hover{color:var(--accent);gap:8px}
.section-more svg{width:13px;height:13px;transition:inherit}

/* Article grid */
.article-grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(290px,1fr));gap:18px}
.article-card{background:var(--card);border:1px solid var(--card-border);border-radius:var(--radius);overflow:hidden;transition:all 0.35s cubic-bezier(0.16,1,0.3,1);text-decoration:none;color:inherit;display:flex;flex-direction:column;position:relative}
.article-card::after{content:'';position:absolute;inset:0;border-radius:inherit;opacity:0;transition:opacity 0.35s ease;background:radial-gradient(600px circle at var(--mx,50%) var(--my,50%),rgba(124,111,240,0.08),transparent 40%);pointer-events:none;z-index:1}
.article-card:hover::after{opacity:1}
.article-card:hover{background:var(--card-hover);border-color:rgba(124,111,240,0.2);transform:translateY(-4px);box-shadow:0 24px 48px rgba(0,0,0,0.35),0 0 0 1px rgba(124,111,240,0.08)}
.article-card>*{position:relative;z-index:2}
.article-card:hover .article-card-title{color:#fff}
.article-card-title{transition:color 0.2s ease}
.article-card-img{width:100%;height:180px;object-fit:cover;display:block;background:linear-gradient(135deg,rgba(124,111,240,0.08),rgba(240,98,160,0.04))}
.card-img-fallback{width:100%;height:180px;display:flex;align-items:center;justify-content:center}
.article-card-body{padding:16px 18px 18px;flex:1;display:flex;flex-direction:column}
.article-card-cat{display:inline-block;padding:2px 9px;border-radius:6px;font-size:11px;font-weight:600;background:rgba(124,111,240,0.1);color:var(--primary-light);margin-bottom:8px;width:fit-content;letter-spacing:0.2px}
.article-card-title{font-size:15px;font-weight:650;line-height:1.4;margin-bottom:6px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;letter-spacing:-0.1px}
.article-card-excerpt{font-size:12.5px;color:var(--text-secondary);line-height:1.55;margin-bottom:12px;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;overflow:hidden;flex:1}
.article-card-meta{display:flex;align-items:center;gap:14px;font-size:11.5px;color:var(--text-muted);flex-wrap:wrap}
.article-card-meta .am-item{display:flex;align-items:center;gap:4px}
.article-card-meta svg{width:13px;height:13px;opacity:0.5}

.empty-state{text-align:center;padding:80px 20px;color:var(--text-muted)}
.empty-state svg{width:56px;height:56px;opacity:0.1;margin-bottom:16px}

/* Sidebar */
.side-card{background:var(--card);border:1px solid var(--card-border);border-radius:var(--radius);padding:22px;margin-bottom:14px;position:relative}
.side-card::before{content:'';position:absolute;top:0;left:0;right:0;height:1px;background:linear-gradient(90deg,transparent,rgba(124,111,240,0.12),transparent)}
.side-card h4{font-size:13.5px;font-weight:700;margin-bottom:14px;display:flex;align-items:center;gap:8px;letter-spacing:-0.1px}
.side-card h4::before{content:'';width:3px;height:14px;border-radius:2px;background:var(--primary)}
.side-link-list{list-style:none;display:flex;flex-direction:column;gap:2px}
.side-link-list a{display:block;padding:8px 12px;border-radius:8px;color:var(--text-secondary);text-decoration:none;font-size:13px;transition:all 0.15s ease}
.side-link-list a:hover,.side-link-list a.active{background:rgba(124,111,240,0.08);color:var(--primary-light)}
.online-box{display:flex;align-items:center;gap:12px;padding:14px 16px;background:rgba(61,214,166,0.04);border-radius:10px;border:1px solid rgba(61,214,166,0.08)}
.online-dot{width:10px;height:10px;border-radius:50%;background:var(--green);box-shadow:0 0 16px rgba(61,214,166,0.5);animation:pulse 2.5s ease-in-out infinite}
@keyframes pulse{0%,100%{opacity:1;transform:scale(1)}50%{opacity:0.3;transform:scale(1.8)}}
.online-num{font-size:24px;font-weight:750;color:var(--green);letter-spacing:-0.5px}
.side-action-link{display:flex;align-items:center;gap:8px;padding:10px 14px;border-radius:9px;color:var(--text-secondary);text-decoration:none;font-size:13px;font-weight:500;background:rgba(255,255,255,0.02);transition:all 0.2s ease}
.side-action-link:hover{background:rgba(255,255,255,0.05);color:var(--text)}

/* Modal */
.modal-overlay{position:fixed;inset:0;background:rgba(0,0,0,0.65);backdrop-filter:blur(12px);z-index:9999;display:none;align-items:center;justify-content:center}
.modal-overlay.show{display:flex}
.modal{background:rgba(20,17,40,0.98);border:1px solid rgba(255,255,255,0.08);border-radius:var(--radius);width:92%;max-width:440px;max-height:80vh;overflow-y:auto;box-shadow:0 24px 80px rgba(0,0,0,0.6);animation:modalIn 0.25s cubic-bezier(0.16,1,0.3,1)}
@keyframes modalIn{from{opacity:0;transform:scale(0.93) translateY(12px)}to{opacity:1;transform:scale(1) translateY(0)}}
.modal-header{display:flex;align-items:center;justify-content:space-between;padding:20px 24px 14px;border-bottom:1px solid rgba(255,255,255,0.06)}
.modal-header h3{font-size:17px;font-weight:700}
.modal-close{width:32px;height:32px;border-radius:8px;border:none;background:rgba(255,255,255,0.05);color:var(--text-secondary);font-size:18px;cursor:pointer;transition:all 0.15s ease;display:flex;align-items:center;justify-content:center}
.modal-close:hover{background:rgba(255,255,255,0.1);color:var(--text)}
.modal-body{padding:14px 24px 24px}
.switch-user-list{display:flex;flex-direction:column;gap:6px}
.switch-user-item{display:flex;align-items:center;gap:14px;padding:12px 14px;border-radius:10px;cursor:pointer;transition:all 0.2s ease;border:1.5px solid transparent;background:rgba(255,255,255,0.02)}
.switch-user-item:hover{background:rgba(124,111,240,0.06);border-color:rgba(124,111,240,0.15);transform:translateX(2px)}
.su-avatar{width:42px;height:42px;border-radius:50%;object-fit:cover;border:2px solid rgba(255,255,255,0.08);flex-shrink:0}
.su-avatar-placeholder{width:42px;height:42px;border-radius:50%;background:linear-gradient(135deg,var(--primary),var(--primary-light));display:flex;align-items:center;justify-content:center;color:#fff;font-size:17px;font-weight:700;flex-shrink:0}
.su-info{flex:1}
.su-name{font-size:14px;font-weight:600}
.su-role{font-size:11.5px;color:var(--text-muted);margin-top:1px}
.su-badge{display:inline-block;font-size:10.5px;padding:2px 8px;border-radius:10px;font-weight:600}
.su-badge-admin{background:rgba(245,200,66,0.1);color:var(--accent-yellow)}
.su-badge-user{background:rgba(124,111,240,0.1);color:var(--primary-light)}
.modal-loading,.modal-empty{text-align:center;padding:32px;color:var(--text-muted);font-size:14px}

/* Back to top */
.back-to-top{position:fixed;bottom:32px;right:32px;width:44px;height:44px;border-radius:50%;background:rgba(20,17,40,0.9);border:1px solid rgba(255,255,255,0.1);color:var(--text-secondary);cursor:pointer;z-index:99;display:flex;align-items:center;justify-content:center;transition:all 0.3s ease;opacity:0;visibility:hidden;transform:translateY(12px);backdrop-filter:blur(12px)}
.back-to-top.show{opacity:1;visibility:visible;transform:translateY(0)}
.back-to-top:hover{background:rgba(124,111,240,0.2);border-color:rgba(124,111,240,0.3);color:#fff;box-shadow:0 8px 28px rgba(124,111,240,0.2);transform:translateY(-3px)}
.back-to-top svg{width:18px;height:18px}

/* Toast */
.toast-container{position:fixed;top:84px;right:24px;z-index:9999;display:flex;flex-direction:column;gap:8px;pointer-events:none}
.toast{background:rgba(20,17,40,0.96);border:1.5px solid rgba(255,255,255,0.1);border-radius:12px;padding:12px 18px;color:var(--text);font-size:13px;font-weight:530;max-width:320px;box-shadow:0 12px 40px rgba(0,0,0,0.4);animation:toastIn 0.35s cubic-bezier(0.16,1,0.3,1),toastOut 0.3s 2.2s ease forwards;display:flex;align-items:center;gap:10px;pointer-events:auto}
@keyframes toastIn{from{opacity:0;transform:translateX(30px)}to{opacity:1;transform:translateX(0)}}
@keyframes toastOut{from{opacity:1}to{opacity:0;transform:translateY(-8px)}}

@media(max-width:960px){
    .container{flex-direction:column}
    .sidebar{width:100%}
    .hero-inner{flex-wrap:wrap}
    .hero-stats{margin-left:0;width:100%;justify-content:space-around;margin-top:16px}
    .article-grid{grid-template-columns:1fr}
    .nav-search{display:none}
    .back-to-top{bottom:20px;right:16px}
}
</style>
</head>
<body>
<div class="bg-grid"></div><div class="bg-glow"></div>

<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">
            <div class="nav-brand-icon">B</div>
            <span class="nav-brand-text">Blog</span>
        </a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link active"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M3 9l9-7 9 7v11a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z"/><polyline points="9 22 9 12 15 12 15 22"/></svg>首页
        </a>
        <div class="nav-dropdown">
            <button class="nav-link" style="background:none;border:none;cursor:pointer;font-family:var(--font)">
                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="7" height="7" rx="1"/><rect x="14" y="3" width="7" height="7" rx="1"/><rect x="3" y="14" width="7" height="7" rx="1"/><rect x="14" y="14" width="7" height="7" rx="1"/></svg>
                分类
            </button>
            <div class="nav-dropdown-content">
                <div class="nav-dropdown-header">文章分类</div>
                <a href="${pageContext.request.contextPath}/index" class="nav-dropdown-item">全部分类</a>
                <c:forEach var="cat" items="${categories}">
                    <a href="${pageContext.request.contextPath}/index?categoryId=${cat.id}" class="nav-dropdown-item">${cat.name}</a>
                </c:forEach>
            </div>
        </div>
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
        <div class="nav-search">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="11" cy="11" r="8"/><path d="M21 21l-4.35-4.35"/></svg>
            <input type="text" id="navSearch" placeholder="搜索文章..." onkeydown="if(event.key==='Enter'){window.location='${pageContext.request.contextPath}/index?keyword='+encodeURIComponent(this.value)}">
        </div>
        <c:choose>
            <c:when test="${not empty sessionScope.loginUser}">
                <a href="${pageContext.request.contextPath}/publish" class="btn-write">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><path d="M12 5v14M5 12h14"/></svg>
                    写文章
                </a>
                <div class="nav-dropdown" style="margin-left:4px">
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
                        <a href="${pageContext.request.contextPath}/publish" class="nav-dropdown-item">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>写文章
                        </a>
                        <c:if test="${sessionScope.loginUser.admin}">
                            <a href="${pageContext.request.contextPath}/admin" class="nav-dropdown-item">
                                <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>管理后台
                            </a>
                        </c:if>
                        <div class="nav-dropdown-divider"></div>
                        <a href="javascript:void(0)" class="nav-dropdown-item" onclick="openSwitchModal()" style="color:var(--accent-yellow)">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M16 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2"/><circle cx="8.5" cy="7" r="4"/><line x1="20" y1="8" x2="20" y2="14"/><line x1="23" y1="11" x2="17" y2="11"/></svg>切换账号
                        </a>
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
    <main class="main-content">
        <c:choose>
            <c:when test="${not empty sessionScope.loginUser}">
                <div class="hero">
                    <div class="hero-inner">
                        <c:choose>
                            <c:when test="${not empty sessionScope.loginUser.avatarPath}">
                                <img src="${pageContext.request.contextPath}/showImage?path=${sessionScope.loginUser.avatarPath}" class="hero-avatar" alt="" onerror="var p=this.parentElement;var d=document.createElement('div');d.className='hero-avatar-ph';d.textContent='${fn:substring(sessionScope.loginUser.username,0,1)}';p.replaceChild(d,this)">
                            </c:when>
                            <c:otherwise><div class="hero-avatar-ph">${fn:substring(sessionScope.loginUser.username,0,1)}</div></c:otherwise>
                        </c:choose>
                        <div class="hero-info">
                            <h2>${sessionScope.loginUser.username}</h2>
                            <div class="hero-email">${not empty sessionScope.loginUser.email?sessionScope.loginUser.email:'未设置邮箱'}</div>
                            <span class="hero-badge">${sessionScope.loginUser.role eq 'admin'?'管理员':'用户'}</span>
                        </div>
                        <div class="hero-stats">
                            <div class="hero-stat"><div class="hero-stat-val c1">${articleCount!=null?articleCount:0}</div><div class="hero-stat-lbl">文章</div></div>
                            <div class="hero-stat"><div class="hero-stat-val c2">${likeCount!=null?likeCount:0}</div><div class="hero-stat-lbl">获赞</div></div>
                            <div class="hero-stat"><div class="hero-stat-val c3">${favoriteCount!=null?favoriteCount:0}</div><div class="hero-stat-lbl">收藏</div></div>
                        </div>
                    </div>
                </div>
            </c:when>
            <c:otherwise>
                <div class="guest-hero">
                    <h1>发现与分享</h1>
                    <p>记录思考，分享知识，让每个想法都有回响</p>
                    <a href="${pageContext.request.contextPath}/register.jsp" class="btn-write" style="font-size:14px;padding:12px 28px">立即加入</a>
                </div>
            </c:otherwise>
        </c:choose>

        <div class="section-hd">
            <h3>${not empty param.keyword?'搜索结果':'最新文章'}</h3>
            <div style="display:flex;align-items:center;gap:14px">
                <span class="section-count">${fn:length(articles)} 篇</span>
                <c:if test="${empty param.keyword}">
                    <a href="${pageContext.request.contextPath}/articleList" class="section-more">
                        查看全部 <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="9 18 15 12 9 6"/></svg>
                    </a>
                </c:if>
            </div>
        </div>

        <c:choose>
            <c:when test="${not empty articles && fn:length(articles) > 0}">
                <div class="article-grid">
                    <c:forEach var="article" items="${articles}">
                        <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="article-card">
                            <c:set var="hasImg" value="${not empty articleImages[article.id]}"/>
                            <c:set var="hasCImg" value="${not empty contentImages[article.id]}"/>
                            <c:set var="cSrc" value="${contentImages[article.id]}"/>
                            <c:choose>
                                <c:when test="${hasImg}">
                                    <img src="${pageContext.request.contextPath}/showImage?path=${articleImages[article.id]}" class="article-card-img" alt="" loading="lazy" onerror="this.onerror=null;this.style.display='none';this.nextElementSibling.style.display='flex'">
                                    <div class="card-img-fallback article-card-img" style="display:none;background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06))">
                                        <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                    </div>
                                </c:when>
                                <c:when test="${hasCImg && fn:startsWith(cSrc,'http')}">
                                    <img src="${cSrc}" class="article-card-img" alt="" loading="lazy" referrerpolicy="no-referrer" onerror="this.onerror=null;this.style.display='none';this.nextElementSibling.style.display='flex'">
                                    <div class="card-img-fallback article-card-img" style="display:none;background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06))">
                                        <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                    </div>
                                </c:when>
                                <c:when test="${hasCImg}">
                                    <img src="${pageContext.request.contextPath}/showImage?path=${cSrc}" class="article-card-img" alt="" loading="lazy" onerror="this.onerror=null;this.style.display='none';this.nextElementSibling.style.display='flex'">
                                    <div class="card-img-fallback article-card-img" style="display:none;background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06))">
                                        <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                    </div>
                                </c:when>
                                <c:otherwise>
                                    <div class="card-img-fallback article-card-img" style="background:linear-gradient(135deg,rgba(124,111,240,0.1),rgba(240,98,160,0.06))">
                                        <svg width="36" height="36" viewBox="0 0 24 24" fill="none" stroke="rgba(255,255,255,0.12)" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                                    </div>
                                </c:otherwise>
                            </c:choose>
                            <div class="article-card-body">
                                <c:if test="${not empty article.categoryName}"><span class="article-card-cat">${article.categoryName}</span></c:if>
                                <h3 class="article-card-title">${article.title}</h3>
                                <p class="article-card-excerpt">${fn:substring(article.content,0,120)}${fn:length(article.content)>120?'...':''}</p>
                                <div class="article-card-meta">
                                    <span>${article.authorName}</span>
                                    <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z"/><circle cx="12" cy="12" r="3"/></svg>${article.readCount}</span>
                                    <span class="am-item"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20.84 4.61a5.5 5.5 0 0 0-7.78 0L12 5.67l-1.06-1.06a5.5 5.5 0 0 0-7.78 7.78l1.06 1.06L12 21.23l7.78-7.78 1.06-1.06a5.5 5.5 0 0 0 0-7.78z"/></svg>${article.likeCount}</span>
                                </div>
                            </div>
                        </a>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="empty-state">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5"><rect x="3" y="3" width="18" height="18" rx="2"/><line x1="9" y1="9" x2="15" y2="15"/><line x1="15" y1="9" x2="9" y2="15"/></svg>
                    <p>暂无文章</p>
                </div>
            </c:otherwise>
        </c:choose>
    </main>

    <aside class="sidebar">
        <%-- 在线人数（实时更新） --%>
        <div class="side-card">
            <h4>在线人数</h4>
            <div class="online-box">
                <div class="online-dot"></div>
                <div class="online-num" id="onlineCount">${applicationScope.onlineCount!=null?applicationScope.onlineCount:0}</div>
                <div style="flex:1;font-size:12px;color:var(--text-muted)">人在线</div>
            </div>
        </div>
        <%-- 快捷导航 --%>
        <div class="side-card">
            <h4>快速导航</h4>
            <a href="${pageContext.request.contextPath}/articleList" class="side-action-link" style="margin-bottom:6px;display:flex;color:var(--primary-light)">
                <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/><polyline points="14 2 14 8 20 8"/></svg>全部文章
            </a>
            <c:if test="${not empty sessionScope.loginUser}">
                <a href="${pageContext.request.contextPath}/favorite?action=list" class="side-action-link" style="margin-bottom:6px;display:flex">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z"/></svg>我的收藏
                </a>
                <a href="${pageContext.request.contextPath}/profile" class="side-action-link" style="display:flex">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>个人中心
                </a>
            </c:if>
        </div>
        <%-- 文章分类 --%>
        <div class="side-card">
            <h4>文章分类</h4>
            <ul class="side-link-list">
                <li><a href="${pageContext.request.contextPath}/index" class="${empty param.categoryId?'active':''}">全部分类</a></li>
                <c:forEach var="cat" items="${categories}">
                    <li><a href="${pageContext.request.contextPath}/index?categoryId=${cat.id}" class="${param.categoryId eq cat.id.toString()?'active':''}">${cat.name}</a></li>
                </c:forEach>
            </ul>
        </div>
        <%-- 管理区域（仅管理员可见） --%>
        <c:if test="${sessionScope.loginUser.admin}">
            <div class="side-card">
                <h4>后台管理</h4>
                <a href="${pageContext.request.contextPath}/admin" class="side-action-link" style="margin-bottom:6px;display:flex;color:var(--primary-light)">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>管理后台
                </a>
                <a href="${pageContext.request.contextPath}/publish" class="side-action-link" style="display:flex">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>发布新文章
                </a>
            </div>
        </c:if>
        <%-- 快捷操作（普通用户可见） --%>
        <c:if test="${not empty sessionScope.loginUser and not sessionScope.loginUser.admin}">
            <div class="side-card">
                <h4>快捷操作</h4>
                <a href="${pageContext.request.contextPath}/publish" class="side-action-link" style="margin-bottom:6px;display:flex;color:var(--primary-light)">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M12 5v14M5 12h14"/></svg>发布新文章
                </a>
                <a href="${pageContext.request.contextPath}/profile" class="side-action-link" style="display:flex">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2"/><circle cx="12" cy="7" r="4"/></svg>个人中心
                </a>
            </div>
        </c:if>
    </aside>
</div>

<button class="back-to-top" id="backTop" onclick="window.scrollTo({top:0,behavior:'smooth'})" title="回到顶部">
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="18 15 12 9 6 15"/></svg>
</button>

<div class="toast-container" id="toastContainer"></div>

<!-- Switch Account Modal -->
<div class="modal-overlay" id="switchModal" onclick="if(event.target===this)closeSwitchModal()">
    <div class="modal">
        <div class="modal-header"><h3>切换账号</h3><button class="modal-close" onclick="closeSwitchModal()">&times;</button></div>
        <div class="modal-body">
            <div class="modal-loading" id="switchLoading">加载中...</div>
            <div class="switch-user-list" id="switchUserList" style="display:none"></div>
            <div class="modal-empty" id="switchEmpty" style="display:none">暂无可切换的账号</div>
        </div>
    </div>
</div>

<script>
// Back to top
(function(){
    var btn=document.getElementById('backTop');
    window.addEventListener('scroll',function(){btn.classList.toggle('show',window.scrollY>500)});
})();

// Toast
function showToast(msg){var c=document.getElementById('toastContainer');var t=document.createElement('div');t.className='toast';t.textContent=msg;c.appendChild(t);setTimeout(function(){if(t.parentNode)t.parentNode.removeChild(t)},2600)}

// Switch account
function openSwitchModal(){
    var m=document.getElementById('switchModal'),l=document.getElementById('switchUserList'),ld=document.getElementById('switchLoading'),e=document.getElementById('switchEmpty');
    m.classList.add('show');l.style.display='none';e.style.display='none';ld.style.display='block';
    fetch('${pageContext.request.contextPath}/userInfo').then(function(r){return r.json()}).then(function(u){
        ld.style.display='none';l.innerHTML='';
        if(!u||u.length===0){e.style.display='block';return}
        l.style.display='flex';
        u.forEach(function(x){
            var d=document.createElement('div');d.className='switch-user-item';d.onclick=function(){switchToUser(x.id)};
            var av=x.avatarPath?'<img src="${pageContext.request.contextPath}/showImage?path='+encodeURIComponent(x.avatarPath)+'" class="su-avatar" alt="">':'<div class="su-avatar-placeholder">'+x.username.charAt(0).toUpperCase()+'</div>';
            var rb=x.role==='admin'?'<span class="su-badge su-badge-admin">管理员</span>':'<span class="su-badge su-badge-user">用户</span>';
            d.innerHTML=av+'<div class="su-info"><div class="su-name">'+x.username+'</div><div class="su-role">'+rb+'</div></div>';
            l.appendChild(d);
        });
    }).catch(function(){ld.style.display='none';e.style.display='block'});
}
function closeSwitchModal(){document.getElementById('switchModal').classList.remove('show')}
function switchToUser(uid){
    var f=document.createElement('form');f.method='POST';f.action='${pageContext.request.contextPath}/switchAccount';
    var i=document.createElement('input');i.type='hidden';i.name='userId';i.value=uid;f.appendChild(i);
    document.body.appendChild(f);f.submit();
}
// Card glow
(function(){
    document.querySelectorAll('.article-card').forEach(function(card){
        card.addEventListener('mousemove',function(e){
            var r=card.getBoundingClientRect();
            card.style.setProperty('--mx',(e.clientX-r.left)+'px');
            card.style.setProperty('--my',(e.clientY-r.top)+'px');
        });
    });
})();
// Online count
(function(){
    function u(){fetch('${pageContext.request.contextPath}/onlineCount').then(function(r){return r.json()}).then(function(d){
        var o=document.getElementById('onlineCount');if(o)o.textContent=d.onlineCount
    }).catch(function(){})}
    setInterval(u,30000);u();
})();
</script>
</body>
</html>
