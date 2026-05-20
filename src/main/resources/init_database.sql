-- =============================================
-- 博客系统数据库初始化脚本
-- =============================================

CREATE DATABASE IF NOT EXISTS blog_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE blog_db;

DROP TABLE IF EXISTS comment_image;
DROP TABLE IF EXISTS article_image;
DROP TABLE IF EXISTS article_favorite;
DROP TABLE IF EXISTS article_like;
DROP TABLE IF EXISTS comment;
DROP TABLE IF EXISTS article;
DROP TABLE IF EXISTS category;
DROP TABLE IF EXISTS user;

-- 用户表
CREATE TABLE IF NOT EXISTS user (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '用户唯一标识',
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password VARCHAR(255) NOT NULL COMMENT '密码',
    email VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
    avatar_path VARCHAR(500) DEFAULT NULL COMMENT '头像路径',
    role VARCHAR(20) DEFAULT 'user' COMMENT '角色: admin/moderator/user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    INDEX idx_username (username),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 文章分类表
CREATE TABLE IF NOT EXISTS category (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '分类唯一标识',
    name VARCHAR(50) NOT NULL UNIQUE COMMENT '分类名称',
    description VARCHAR(200) DEFAULT NULL COMMENT '分类描述',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章分类表';

-- 文章表
CREATE TABLE IF NOT EXISTS article (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '文章唯一标识',
    title VARCHAR(200) NOT NULL COMMENT '文章标题',
    content TEXT NOT NULL COMMENT '文章内容',
    author_id INT NOT NULL COMMENT '作者ID',
    category_id INT DEFAULT NULL COMMENT '分类ID',
    read_count INT DEFAULT 0 COMMENT '阅读次数',
    commentCount INT DEFAULT 0 COMMENT '评论计数',
    likeCount INT DEFAULT 0 COMMENT '点赞计数',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_author_id (author_id),
    INDEX idx_category_id (category_id),
    INDEX idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章表';

-- 评论表
CREATE TABLE IF NOT EXISTS comment (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '评论唯一标识',
    articleId INT NOT NULL COMMENT '文章ID',
    userId INT NOT NULL COMMENT '用户ID',
    content TEXT NOT NULL COMMENT '评论内容',
    imagePath VARCHAR(500) DEFAULT NULL COMMENT '评论图片',
    commentTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
    INDEX idx_articleId (articleId),
    INDEX idx_userId (userId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论表';

-- 点赞表
CREATE TABLE IF NOT EXISTS article_like (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '点赞唯一标识',
    articleId INT NOT NULL COMMENT '文章ID',
    userId INT NOT NULL COMMENT '用户ID',
    likeTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
    UNIQUE KEY uk_article_user (articleId, userId),
    INDEX idx_articleId (articleId),
    INDEX idx_userId (userId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章点赞表';

-- 收藏表
CREATE TABLE IF NOT EXISTS article_favorite (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '收藏唯一标识',
    articleId INT NOT NULL COMMENT '文章ID',
    userId INT NOT NULL COMMENT '用户ID',
    favoriteTime TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    UNIQUE KEY uk_article_user (articleId, userId),
    INDEX idx_articleId (articleId),
    INDEX idx_userId (userId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章收藏表';

-- 文章图片表
CREATE TABLE IF NOT EXISTS article_image (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '图片唯一标识',
    articleId INT NOT NULL COMMENT '文章ID',
    imagePath VARCHAR(500) NOT NULL COMMENT '图片路径',
    sortOrder INT DEFAULT 0 COMMENT '排序',
    INDEX idx_articleId (articleId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章图片表';

-- 评论图片表
CREATE TABLE IF NOT EXISTS comment_image (
    id INT AUTO_INCREMENT PRIMARY KEY COMMENT '图片唯一标识',
    commentId INT NOT NULL COMMENT '评论ID',
    imagePath VARCHAR(500) NOT NULL COMMENT '图片路径',
    sortOrder INT DEFAULT 0 COMMENT '排序',
    INDEX idx_commentId (commentId)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论图片表';

-- 初始数据
INSERT INTO category (name, description) VALUES
('Java', 'Java编程语言相关文章'),
('Python', 'Python编程语言相关文章'),
('前端', '前端开发技术（HTML/CSS/JavaScript）'),
('数据库', '数据库技术与应用'),
('框架', '各种开发框架介绍与使用'),
('工具', '开发工具与效率技巧'),
('杂谈', '技术杂谈与心得体会');

INSERT INTO user (username, password, email, role) VALUES
('admin', '123456', 'admin@example.com', 'admin'),
('user1', '123456', 'user1@example.com', 'user'),
('user2', '123456', 'user2@example.com', 'user');

INSERT INTO article (title, content, author_id, category_id) VALUES
('Java基础入门', 'Java是一门面向对象的编程语言，具有跨平台、安全性高等特点。\n\n主要特性：\n- 面向对象\n- 跨平台\n- 自动内存管理\n- 丰富的API', 1, 1),
('Python数据分析', 'Python在数据分析领域应用广泛，拥有numpy、pandas等强大的库。\n\n常用库：\n- numpy：数值计算\n- pandas：数据处理\n- matplotlib：数据可视化', 1, 2),
('Vue.js入门指南', 'Vue.js是一款渐进式JavaScript框架，易学易用。\n\n核心概念：\n- 组件化开发\n- 响应式数据\n- 虚拟DOM', 2, 3),
('MySQL优化技巧', '数据库性能优化是开发中的重要环节。\n\n优化策略：\n- 索引优化\n- 查询优化\n- 缓存策略', 3, 4),
('Spring Boot实战', 'Spring Boot简化了Spring应用的开发。\n\n主要优势：\n- 自动配置\n- 独立运行\n- 社区成熟', 1, 5);

SELECT '数据库初始化完成！' AS result;
