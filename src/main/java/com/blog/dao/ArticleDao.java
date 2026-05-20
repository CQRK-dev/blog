package com.blog.dao;

import com.blog.model.Article;
import com.blog.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 文章 DAO —— 和 article 表打交道的地方。
 * 负责文章的增删改查、按作者/分类查找、关键词搜索、阅读量/评论数/点赞数的增减等操作。
 * 核心的 extractArticle 方法能把数据库查出来的每一行记录组装成一个 Article 对象，方便上层使用。
 */
public class ArticleDao {

    /**
     * 新增一篇文章，直接插入数据库。
     * 如果分类没选（categoryId 为空），就存成 NULL。

     */
    public boolean addArticle(Article article) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO article (title, content, author_id, category_id, commentCount, likeCount) VALUES (?, ?, ?, ?, 0, 0)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, article.getTitle());
            pstmt.setString(2, article.getContent());
            pstmt.setInt(3, article.getAuthorId());
            if (article.getCategoryId() != null) {
                pstmt.setInt(4, article.getCategoryId());
            } else {
                pstmt.setNull(4, java.sql.Types.INTEGER);
            }
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[ArticleDao] 新增文章成功: " + article.getTitle());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 新增文章失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 新增一篇文章，并返回数据库自动生成的文章 ID。

     */
    public int addArticleReturnId(Article article) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO article (title, content, author_id, category_id, commentCount, likeCount) VALUES (?, ?, ?, ?, 0, 0)";
            pstmt = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            pstmt.setString(1, article.getTitle());
            pstmt.setString(2, article.getContent());
            pstmt.setInt(3, article.getAuthorId());
            if (article.getCategoryId() != null) {
                pstmt.setInt(4, article.getCategoryId());
            } else {
                pstmt.setNull(4, java.sql.Types.INTEGER);
            }
            pstmt.executeUpdate();
            rs = pstmt.getGeneratedKeys();
            if (rs.next()) {
                int id = rs.getInt(1);
                System.out.println("[ArticleDao] 新增文章成功，返回ID: " + id);
                return id;
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 新增文章失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return -1;
    }

    /**
     * 根据文章 ID 查找单篇文章。

     */
    public Article findById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return extractArticle(rs);
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 查询文章失败, id=" + id + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return null;
    }

    /**
     * 查出所有文章，按创建时间倒序排列（最新的在最前面）。

     */
    public List<Article> listAll() {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "ORDER BY a.created_at DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 查询文章列表失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 查询某个作者写的所有文章，按创建时间倒序排列。

     */
    public List<Article> listByAuthor(int authorId) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.author_id = ? " +
                         "ORDER BY a.created_at DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, authorId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 按作者查询文章失败, authorId=" + authorId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 查询某个分类下的所有文章，按创建时间倒序排列。

     */
    public List<Article> listByCategory(int categoryId) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.category_id = ? " +
                         "ORDER BY a.created_at DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, categoryId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 按分类查询文章失败, categoryId=" + categoryId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 删除一篇文章。为了防止留下孤儿数据，会先把文章相关的评论图片、评论、点赞、收藏、文章图片全部删掉，
     * 最后再删文章本身。整个过程在一个事务里完成，中间任何一步出问题都会回滚。

     */
    public boolean deleteArticle(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            try {
                pstmt = conn.prepareStatement("DELETE FROM comment_image WHERE commentId IN (SELECT id FROM comment WHERE articleId = ?)");
                pstmt.setInt(1, id);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM comment WHERE articleId = ?");
                pstmt.setInt(1, id);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM article_like WHERE articleId = ?");
                pstmt.setInt(1, id);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM article_favorite WHERE articleId = ?");
                pstmt.setInt(1, id);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM article_image WHERE articleId = ?");
                pstmt.setInt(1, id);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM article WHERE id = ?");
                pstmt.setInt(1, id);
                int result = pstmt.executeUpdate();

                conn.commit();
                if (result > 0) {
                    System.out.println("[ArticleDao] 删除文章成功, id=" + id);
                }
                return result > 0;
            } catch (SQLException e) {
                conn.rollback();
                System.err.println("[ArticleDao] 删除文章事务回滚, id=" + id + ": " + e.getMessage());
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 删除文章失败, id=" + id + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 更新文章的标题、内容和分类。

     */
    public boolean updateArticle(Article article) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE article SET title = ?, content = ?, category_id = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, article.getTitle());
            pstmt.setString(2, article.getContent());
            if (article.getCategoryId() != null) {
                pstmt.setInt(3, article.getCategoryId());
            } else {
                pstmt.setNull(3, java.sql.Types.INTEGER);
            }
            pstmt.setInt(4, article.getId());
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[ArticleDao] 更新文章成功, id=" + article.getId());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 更新文章失败, id=" + article.getId() + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 给文章的阅读量加 1。

     */
    public boolean incrementReadCount(int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE article SET read_count = read_count + 1 WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 增加阅读量失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 更新文章的评论数。delta 是变化量，新增评论时传 1，删除评论时传 -1。

     */
    public boolean updateCommentCount(int articleId, int delta) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE article SET commentCount = commentCount + ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, delta);
            pstmt.setInt(2, articleId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 更新评论数失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 更新文章的点赞数。delta 同上，点赞时传 1，取消点赞时传 -1。

     */
    public boolean updateLikeCount(int articleId, int delta) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE article SET likeCount = likeCount + ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, delta);
            pstmt.setInt(2, articleId);
            return pstmt.executeUpdate() > 0;
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 更新点赞数失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 根据关键词搜索文章，同时匹配标题和内容。

     */
    public List<Article> searchByKeyword(String keyword) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.title LIKE ? OR a.content LIKE ? " +
                         "ORDER BY a.created_at DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, "%" + keyword + "%");
            pstmt.setString(2, "%" + keyword + "%");
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 搜索文章失败, keyword=" + keyword + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 统计某个作者一共写了多少篇文章。

     */
    public int countByAuthor(int authorId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article WHERE author_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, authorId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 统计作者文章数失败, authorId=" + authorId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 从 ResultSet 的当前行中提取数据，组装成一个 Article 对象。

     */
    private Article extractArticle(ResultSet rs) throws SQLException {
        Article article = new Article();
        article.setId(rs.getInt("id"));
        article.setTitle(rs.getString("title"));
        article.setContent(rs.getString("content"));
        article.setAuthorId(rs.getInt("author_id"));
        int categoryId = rs.getInt("category_id");
        article.setCategoryId(rs.wasNull() ? null : categoryId);
        article.setReadCount(rs.getInt("read_count"));
        article.setCommentCount(rs.getInt("commentCount"));
        article.setLikeCount(rs.getInt("likeCount"));
        article.setCreatedAt(rs.getTimestamp("created_at"));
        article.setAuthorName(rs.getString("author_name"));
        article.setCategoryName(rs.getString("category_name"));
        return article;
    }

    /**
     * 统计数据库中一共有多少篇文章。
     *
     * @return 文章总数
     */
    public int countAll() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 统计文章总数失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 分页查询文章列表（不带任何筛选条件）。
     * offset 表示跳过前几条，limit 表示最多取几条。
     * 搭配 getTotalCount() 使用即可实现分页。
     *
     * @param offset 跳过的记录数
     * @param limit  最多取几条
     * @return 当前页的文章列表
     */
    public List<Article> findByPage(int offset, int limit) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "ORDER BY a.created_at DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            pstmt.setInt(2, offset);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 分页查询文章失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 统计文章总数。和 countAll() 功能一样，给分页用的别名。
     *
     * @return 文章总数
     */
    public int getTotalCount() {
        return countAll();
    }

    /**
     * 按分类分页查询文章。
     *
     * @param offset     跳过的记录数
     * @param limit      最多取几条
     * @param categoryId 分类 ID
     * @return 该分类当前页的文章列表
     */
    public List<Article> findByCategory(int offset, int limit, Integer categoryId) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.category_id = ? " +
                         "ORDER BY a.created_at DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, categoryId);
            pstmt.setInt(2, limit);
            pstmt.setInt(3, offset);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 按分类分页查询文章失败, categoryId=" + categoryId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 统计某个分类下的文章总数。
     *
     * @param categoryId 分类 ID
     * @return 该分类下的文章数量
     */
    public int getTotalCountByCategory(Integer categoryId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article WHERE category_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, categoryId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 统计分类文章数失败, categoryId=" + categoryId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 按作者分页查询文章。
     *

     */
    public List<Article> findByUser(int offset, int limit, Integer userId) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.author_id = ? " +
                         "ORDER BY a.created_at DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, limit);
            pstmt.setInt(3, offset);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 按作者分页查询文章失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 统计某个作者的文章总数。
     * 和 countByAuthor() 功能一样，给分页用的别名。
     *
     * @param userId 作者的用户 ID
     * @return 该作者的文章数量
     */
    public int getTotalCountByUser(Integer userId) {
        return countByAuthor(userId);
    }

    /**
     * 关键词搜索，支持分页。

     */
    public List<Article> findBySearch(int offset, int limit, String keyword) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE a.title LIKE ? OR a.content LIKE ? " +
                         "ORDER BY a.created_at DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, "%" + keyword + "%");
            pstmt.setString(2, "%" + keyword + "%");
            pstmt.setInt(3, limit);
            pstmt.setInt(4, offset);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 分页搜索文章失败, keyword=" + keyword + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 统计关键词搜索的结果总数。
     *
     * @param keyword 搜索关键词
     * @return 匹配到的文章总数
     */
    public int getTotalCountBySearch(String keyword) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article WHERE title LIKE ? OR content LIKE ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, "%" + keyword + "%");
            pstmt.setString(2, "%" + keyword + "%");
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 统计搜索结果数失败, keyword=" + keyword + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 获取最近发布的 N 篇文章。
     * 按创建时间倒序排列，只取前 limit 条。
     *
     * @param limit 需要获取的文章数量
     * @return 最近的文章列表
     */
    public List<Article> listRecent(int limit) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article a " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "ORDER BY a.created_at DESC LIMIT ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, limit);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[ArticleDao] 查询最近文章失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }
}
