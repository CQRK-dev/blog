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
 * 收藏 DAO —— 管理 article_favorite 表。
 * 用户可以把喜欢的文章收藏起来，之后在个人中心查看自己的收藏列表。
 * 用的是 INSERT IGNORE，重复收藏不会报错，但也不会重复插入。
 */
public class FavoriteDao {

    /**
     * 收藏一篇文章。如果已经收藏过了，INSERT IGNORE 会直接忽略，不会重复插入。
     *
     * @param userId    用户 ID
     * @param articleId 文章 ID
     * @return 成功收藏返回 true（已经收藏过的情况下返回 false，因为没插入新行）
     */
    public boolean addFavorite(int userId, int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT IGNORE INTO article_favorite (userId, articleId) VALUES (?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, articleId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[FavoriteDao] 收藏成功, userId=" + userId + ", articleId=" + articleId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[FavoriteDao] 收藏失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 取消收藏。从收藏表中删掉对应的记录。
     *
     * @param userId    用户 ID
     * @param articleId 文章 ID
     * @return 取消成功返回 true
     */
    public boolean removeFavorite(int userId, int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM article_favorite WHERE userId = ? AND articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, articleId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[FavoriteDao] 取消收藏成功, userId=" + userId + ", articleId=" + articleId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[FavoriteDao] 取消收藏失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 检查某个用户是否已经收藏了某篇文章。
     *
     * @param userId    用户 ID
     * @param articleId 文章 ID
     * @return 已收藏返回 true，未收藏返回 false
     */
    public boolean isFavorited(int userId, int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article_favorite WHERE userId = ? AND articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, articleId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("[FavoriteDao] 查询收藏状态失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return false;
    }

    /**
     * 查出一个用户收藏的所有文章，按收藏时间倒序排列（最新收藏的在最前面）。
     * 联表带出作者名和分类名，方便页面展示。
     *
     * @param userId 用户 ID
     * @return 收藏的文章列表
     */
    public List<Article> listFavoritesByUser(int userId) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name " +
                         "FROM article_favorite af " +
                         "JOIN article a ON af.articleId = a.id " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE af.userId = ? " +
                         "ORDER BY af.favoriteTime DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                articles.add(extractArticle(rs));
            }
        } catch (SQLException e) {
            System.err.println("[FavoriteDao] 查询用户收藏列表失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }

    /**
     * 统计某个用户一共收藏了多少篇文章。
     *
     * @param userId 用户 ID
     * @return 收藏数量
     */
    public int countByUser(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article_favorite WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[FavoriteDao] 统计收藏数失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 从 ResultSet 的当前行中提取数据，组装成一个 Article 对象。
     * 跟 ArticleDao 里的 extractArticle 逻辑一样，保证收藏列表查出来的文章字段完整。
     *
     * @param rs 数据库查询结果集
     * @return 组装好的 Article 对象
     * @throws SQLException 读取数据出错时抛出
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
}
