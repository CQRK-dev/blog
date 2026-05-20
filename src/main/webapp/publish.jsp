<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>发布文章 — 博客系统</title>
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

        .container { max-width:800px; margin:0 auto; padding:28px 24px; position:relative; z-index:1; }

        .section-card { background:var(--card); border:1px solid var(--border); border-radius:var(--radius); padding:28px; }
        .section-card h2 { font-size:20px; font-weight:700; margin-bottom:24px; }

        .form-group { margin-bottom:20px; }
        .form-group label { display:block; font-size:14px; font-weight:600; color:var(--text-secondary); margin-bottom:8px; }
        .form-group input,.form-group select { width:100%; padding:12px 14px; border:1.5px solid var(--border); border-radius:var(--radius-sm); font-size:14px; outline:none; transition:var(--transition); background:var(--surface); color:var(--text); }
        .form-group input:focus,.form-group select:focus { border-color:var(--primary); box-shadow:0 0 0 3px rgba(108,92,231,0.15); }
        .form-group textarea { width:100%; padding:14px; border:1.5px solid var(--border); border-radius:var(--radius-sm); font-size:14px; outline:none; transition:var(--transition); background:var(--surface); color:var(--text); min-height:300px; resize:vertical; font-family:inherit; }
        .form-group textarea:focus { border-color:var(--primary); box-shadow:0 0 0 3px rgba(108,92,231,0.15); }
        .form-group textarea::placeholder { color:var(--text-muted); }

        .form-row { display:flex; gap:16px; }
        .form-row .form-group { flex:1; }

        .btn { padding:12px 28px; border:none; border-radius:var(--radius-sm); font-size:14px; font-weight:600; cursor:pointer; transition:var(--transition); }
        .btn-primary { background:linear-gradient(135deg,var(--primary),var(--primary-light)); color:white; }
        .btn-primary:hover { transform:translateY(-1px); box-shadow:0 4px 12px rgba(108,92,231,0.3); }
        .btn-secondary { background:var(--surface); color:var(--text-secondary); border:1px solid var(--border); }
        .btn-secondary:hover { background:var(--card); }

        .form-actions { display:flex; gap:12px; justify-content:flex-end; margin-top:24px; }

        .alert { padding:12px 16px; border-radius:var(--radius-sm); font-size:13px; margin-bottom:20px; }
        .alert-error { background:rgba(239,68,68,0.1); color:var(--red); border:1px solid rgba(239,68,68,0.2); }
    </style>
</head>
<body>
<div class="bg-orbs"></div>

<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">Blog</a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link">首页</a>
        <a href="${pageContext.request.contextPath}/profile" class="nav-link">个人中心</a>
    </div>
</nav>

<div class="container">
    <div class="section-card">
        <h2>${article != null ? '编辑文章' : '发布新文章'}</h2>

        <c:if test="${not empty error}">
            <div class="alert alert-error">${error}</div>
        </c:if>

        <form action="${pageContext.request.contextPath}/publish" method="post" enctype="multipart/form-data">
            <input type="hidden" name="id" value="${article != null ? article.id : ''}">

            <div class="form-group">
                <label>标题</label>
                <input type="text" name="title" value="${article != null ? article.title : ''}" placeholder="请输入文章标题" required>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>分类</label>
                    <select name="categoryId">
                        <option value="">请选择分类</option>
                        <c:forEach items="${categories}" var="cat">
                            <option value="${cat.id}" ${article != null && article.categoryId == cat.id ? 'selected' : ''}>${cat.name}</option>
                        </c:forEach>
                    </select>
                </div>
            </div>

            <div class="form-group">
                <label>内容</label>
                <textarea name="content" placeholder="请输入文章内容...">${article != null ? article.content : ''}</textarea>
            </div>

            <div class="form-group">
                <label>上传封面图片 (可选)</label>
                <input type="file" name="image" accept="image/*" style="color:var(--text-secondary);">
            </div>

            <div class="form-actions">
                <a href="${pageContext.request.contextPath}/index" class="btn btn-secondary">取消</a>
                <button type="submit" class="btn btn-primary">${article != null ? '更新文章' : '发布文章'}</button>
            </div>
        </form>
    </div>
</div>
</body>
</html>