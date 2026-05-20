<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>编辑文章 — 博客系统</title>
    <style>
        :root { --primary:#7C6FF0; --primary-light:#9B8FF0; --accent:#F062A0; --accent-yellow:#F5C842; --green:#3DD6A6; --red:#F5526E; --bg:#06050F; --surface:#0D0B1B; --card:rgba(255,255,255,0.025); --card-border:rgba(255,255,255,0.06); --text:#EDECF2; --text-secondary:#9898B0; --text-muted:#5E5E78; --border:rgba(255,255,255,0.06); --radius:18px; --radius-sm:13px; --radius-xs:9px; --transition:0.22s cubic-bezier(0.16,1,0.3,1); --font:'Inter','SF Pro Display','PingFang SC','Microsoft YaHei',system-ui,-apple-system,sans-serif; }
        * { margin:0; padding:0; box-sizing:border-box; }
        body { font-family:'Inter','PingFang SC','Microsoft YaHei',system-ui,-apple-system,sans-serif; background:var(--bg); color:var(--text); min-height:100vh; }

        .bg-orbs { position:fixed; inset:0; pointer-events:none; z-index:0; overflow:hidden; }
        .bg-orbs::before { content:''; position:absolute; width:600px; height:600px; background:radial-gradient(circle,rgba(108,92,231,0.15) 0%,transparent 70%); top:-200px; left:-150px; border-radius:50%; }
        .bg-orbs::after { content:''; position:absolute; width:500px; height:500px; background:radial-gradient(circle,rgba(244,114,182,0.12) 0%,transparent 70%); bottom:-180px; right:-100px; border-radius:50%; }

        .navbar{position:sticky;top:0;z-index:100;background:rgba(6,5,15,0.78);backdrop-filter:blur(32px) saturate(200%);border-bottom:1px solid transparent;background-image:linear-gradient(rgba(6,5,15,0.78),rgba(6,5,15,0.78)),linear-gradient(90deg,rgba(124,111,240,0.2),rgba(240,98,160,0.15),rgba(124,111,240,0.2));background-origin:border-box;background-clip:padding-box,border-box}
        .navbar-inner{max-width:1280px;margin:0 auto;display:flex;align-items:center;height:64px;padding:0 24px;gap:4px}
        .nav-brand{display:flex;align-items:center;gap:10px;text-decoration:none;margin-right:32px}
        .nav-brand-icon{width:36px;height:36px;border-radius:10px;background:linear-gradient(135deg,var(--primary),var(--primary-light));display:flex;align-items:center;justify-content:center;color:#fff;font-size:17px;font-weight:800;box-shadow:0 4px 20px rgba(124,111,240,0.25)}
        .nav-brand-text{font-size:18px;font-weight:750;color:var(--text);letter-spacing:-0.4px}
        .nav-link{display:inline-flex;align-items:center;gap:6px;padding:8px 16px;border-radius:10px;color:var(--text-secondary);text-decoration:none;font-size:13.5px;font-weight:530;transition:all 0.2s ease}
        .nav-link:hover{color:var(--text);background:rgba(255,255,255,0.06)}

        .container { max-width:860px; margin:0 auto; padding:32px 24px 48px; position:relative; z-index:1; }
        .page-header { margin-bottom:28px; }
        .page-header h1 { font-size:28px; font-weight:800; }
        .page-header p { font-size:14px; color:var(--text-muted); margin-top:4px; }

        .section-card { background:var(--card); border:1px solid var(--border); border-radius:var(--radius); padding:32px; }

        .form-group { margin-bottom:22px; }
        .form-group label { display:flex; align-items:center; gap:8px; font-size:14px; font-weight:600; color:var(--text-secondary); margin-bottom:8px; }
        .form-group label .label-icon { width:4px; height:16px; background:var(--primary); border-radius:2px; }
        .form-group input[type="text"],.form-group select,.form-group textarea { width:100%; padding:13px 16px; border:1.5px solid var(--border); border-radius:var(--radius-xs); font-size:14px; outline:none; transition:var(--transition); background:var(--surface); color:var(--text); font-family:inherit; }
        .form-group input:focus,.form-group select:focus,.form-group textarea:focus { border-color:var(--primary); box-shadow:0 0 0 3px rgba(108,92,231,0.12); }
        .form-group textarea { min-height:340px; resize:vertical; line-height:1.8; }
        .form-group select option { background:var(--surface); color:var(--text); }

        .file-upload-area { position:relative; }
        .file-upload-box { display:flex; align-items:center; gap:16px; padding:20px 24px; border:2px dashed var(--border); border-radius:var(--radius-sm); cursor:pointer; transition:all var(--transition); background:rgba(255,255,255,0.02); }
        .file-upload-box:hover { border-color:var(--primary); background:rgba(108,92,231,0.06); }
        .file-upload-box.has-file { border-style:solid; border-color:rgba(108,92,231,0.3); background:rgba(108,92,231,0.06); }
        .file-upload-icon { width:48px; height:48px; border-radius:var(--radius-xs); background:rgba(108,92,231,0.12); display:flex; align-items:center; justify-content:center; flex-shrink:0; }
        .file-upload-icon svg { width:22px; height:22px; color:var(--primary-light); }
        .file-upload-text { flex:1; }
        .file-upload-title { font-size:14px; font-weight:600; }
        .file-upload-hint { font-size:12px; color:var(--text-muted); }
        .file-upload-box input[type="file"] { position:absolute; inset:0; opacity:0; cursor:pointer; }
        .file-name { font-size:13px; color:var(--primary-light); margin-top:10px; display:none; }

        .existing-images { margin-bottom:22px; }
        .existing-images .label { display:flex; align-items:center; gap:8px; font-size:14px; font-weight:600; color:var(--text-secondary); margin-bottom:12px; }
        .existing-images .label .label-icon { width:4px; height:16px; background:var(--primary); border-radius:2px; }
        .image-grid { display:flex; gap:12px; flex-wrap:wrap; }
        .image-item { position:relative; width:120px; height:90px; border-radius:var(--radius-xs); overflow:hidden; border:2px solid var(--border); transition:var(--transition); }
        .image-item:hover { border-color:var(--red); }
        .image-item img { width:100%; height:100%; object-fit:cover; }
        .image-item .delete-btn { position:absolute; top:4px; right:4px; width:24px; height:24px; border-radius:50%; background:rgba(239,68,68,0.85); color:#fff; border:none; cursor:pointer; font-size:14px; line-height:1; display:flex; align-items:center; justify-content:center; opacity:0; transition:var(--transition); }
        .image-item:hover .delete-btn { opacity:1; }
        .no-images { font-size:13px; color:var(--text-muted); padding:12px 0; }

        .form-actions { display:flex; gap:12px; justify-content:flex-end; margin-top:28px; padding-top:24px; border-top:1px solid var(--border); }
        .btn { padding:12px 28px; border:none; border-radius:24px; font-size:14px; font-weight:600; cursor:pointer; transition:var(--transition); font-family:inherit; text-decoration:none; display:inline-flex; align-items:center; gap:8px; }
        .btn-primary { background:linear-gradient(135deg,var(--primary),var(--primary-light)); color:#fff; }
        .btn-primary:hover { transform:translateY(-2px); box-shadow:0 8px 24px rgba(108,92,231,0.35); }
        .btn-secondary { background:var(--surface); color:var(--text-secondary); border:1.5px solid var(--border); }
        .btn-secondary:hover { background:rgba(255,255,255,0.06); color:var(--text); }

        .alert { padding:14px 18px; border-radius:var(--radius-xs); font-size:13.5px; margin-bottom:20px; display:flex; align-items:center; gap:8px; }
        .alert-error { background:rgba(239,68,68,0.1); color:var(--red); border:1px solid rgba(239,68,68,0.2); }

        @media (max-width:640px) { .section-card { padding:20px; } }
    </style>
</head>
<body>
<div class="bg-orbs"></div>

<nav class="navbar">
    <div class="navbar-inner">
        <a href="${pageContext.request.contextPath}/index" class="nav-brand">
            <div class="nav-brand-icon">B</div>
            <span class="nav-brand-text">Blog</span>
        </a>
        <a href="${pageContext.request.contextPath}/index" class="nav-link">← 返回首页</a>
        <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="nav-link">返回文章</a>
    </div>
</nav>

<div class="container">
    <div class="page-header">
        <h1>编辑文章</h1>
        <p>修改文章内容和图片</p>
    </div>

    <c:if test="${not empty error}">
        <div class="alert alert-error"><svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><circle cx="12" cy="12" r="10"/><line x1="15" y1="9" x2="9" y2="15"/><line x1="9" y1="9" x2="15" y2="15"/></svg>${error}</div>
    </c:if>

    <div class="section-card">
        <form action="${pageContext.request.contextPath}/updateArticle" method="post" enctype="multipart/form-data">
            <input type="hidden" name="id" value="${article.id}">

            <div class="form-group">
                <label><span class="label-icon"></span>标题</label>
                <input type="text" name="title" value="${article.title}" required>
            </div>

            <div class="form-group">
                <label><span class="label-icon"></span>分类</label>
                <select name="categoryId">
                    <option value="">-- 选择分类 --</option>
                    <c:forEach items="${categories}" var="cat">
                        <option value="${cat.id}" ${article.categoryId eq cat.id ? 'selected' : ''}>${cat.name}</option>
                    </c:forEach>
                </select>
            </div>

            <div class="form-group">
                <label><span class="label-icon"></span>内容</label>
                <textarea name="content" required>${article.content}</textarea>
            </div>

            <!-- Existing images -->
            <c:if test="${not empty existingImages && existingImages.size() > 0}">
                <div class="existing-images">
                    <div class="label"><span class="label-icon"></span>已有图片 <span style="font-weight:400;color:var(--text-muted);font-size:12px;">(${existingImages.size()}张，悬停显示删除按钮)</span></div>
                    <div class="image-grid">
                        <c:forEach items="${existingImages}" var="img">
                            <div class="image-item">
                                <img src="${pageContext.request.contextPath}/showImage?path=${img.imagePath}" alt="">
                                <button type="button" class="delete-btn" title="删除图片" onclick="deleteImage(${img.id}, this)">&times;</button>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </c:if>

            <!-- New image upload -->
            <div class="form-group">
                <label><span class="label-icon"></span>新增图片</label>
                <div class="file-upload-area">
                    <div class="file-upload-box" id="fileUploadBox">
                        <div class="file-upload-icon">
                            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="8.5" cy="8.5" r="1.5"/><polyline points="21 15 16 10 5 21"/></svg>
                        </div>
                        <div class="file-upload-text">
                            <div class="file-upload-title">点击上传新图片</div>
                            <div class="file-upload-hint">支持 JPG / PNG / GIF / WebP</div>
                        </div>
                        <input type="file" name="images" accept="image/*" onchange="showFileName(this)" multiple>
                    </div>
                    <div class="file-name" id="fileName"></div>
                </div>
            </div>

            <div class="form-actions">
                <a href="${pageContext.request.contextPath}/article?id=${article.id}" class="btn btn-secondary">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><line x1="18" y1="6" x2="6" y2="18"/><line x1="6" y1="6" x2="18" y2="18"/></svg>
                    取消
                </a>
                <button type="submit" class="btn btn-primary">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"><path d="M20 6L9 17l-5-5"/></svg>
                    保存修改
                </button>
            </div>
        </form>
    </div>
</div>

<script>
function deleteImage(imageId, btn) {
    if (!confirm('确定删除这张图片?')) return;
    fetch('${pageContext.request.contextPath}/deleteArticleImage', {
        method: 'POST',
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'imageId=' + imageId
    })
    .then(function(r) { return r.json(); })
    .then(function(data) {
        if (data.ok) {
            var item = btn.closest('.image-item');
            item.style.transition = 'all 0.25s ease';
            item.style.opacity = '0';
            item.style.transform = 'scale(0.8)';
            setTimeout(function() { item.remove(); updateImageCount(); }, 250);
        } else {
            alert('删除失败: ' + (data.error || '未知错误'));
        }
    });
}

function updateImageCount() {
    var grid = document.querySelector('.image-grid');
    var label = document.querySelector('.existing-images .label');
    if (grid && label) {
        var count = grid.querySelectorAll('.image-item').length;
        if (count === 0) {
            document.querySelector('.existing-images').style.display = 'none';
        }
    }
}

function showFileName(input) {
    var box = document.getElementById('fileUploadBox');
    var nameEl = document.getElementById('fileName');
    if (input.files && input.files.length > 0) {
        box.classList.add('has-file');
        var names = [];
        for (var i = 0; i < input.files.length; i++) names.push(input.files[i].name);
        nameEl.textContent = '已选择: ' + names.join(', ');
        nameEl.style.display = 'block';
    } else {
        box.classList.remove('has-file');
        nameEl.style.display = 'none';
    }
}
</script>
</body>
</html>
