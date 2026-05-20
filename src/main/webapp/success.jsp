<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>操作成功</title>
    <style>
        body { font-family: 'Microsoft YaHei', sans-serif; background: #f5f5f5; display: flex; align-items: center; justify-content: center; min-height: 100vh; }
        .box { background: white; padding: 50px; border-radius: 12px; text-align: center; box-shadow: 0 4px 20px rgba(0,0,0,0.1); }
        .icon { font-size: 60px; margin-bottom: 20px; color: #27ae60; }
        h2 { color: #27ae60; margin-bottom: 10px; }
        p { color: #888; margin-bottom: 25px; }
        a { color: #667eea; text-decoration: none; font-size: 14px; }
        a:hover { text-decoration: underline; }
    </style>
</head>
<body>
    <div class="box">
        <div class="icon">&#10004;</div>
        <h2>操作成功</h2>
        <p>${not empty message ? message : '操作已完成'}</p>
        <a href="${pageContext.request.contextPath}/index">返回首页</a>
    </div>
</body>
</html>
