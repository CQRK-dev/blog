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
 * 点赞 DAO —— 管理 article_like 表。
 * 用户可以对文章点赞，也可以取消点赞。
 * 用 INSERT IGNORE 防止重复点赞，同时提供统计功能：
 * 能查某个用户点过多少赞、某个作者收到了多少赞、某个用户点赞过的文章列表。
 */
public class LikeDao {

    /**
     * 给一篇文章点赞。如果已经点过了，INSERT IGNORE 会直接忽略。
     *
     * @param userId    用户 ID
     * @param articleId 文章 ID
     * @return 点赞成功返回 true（重复点赞返回 false）
     */
    public boolean addLike(int userId, int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT IGNORE INTO article_like (userId, articleId) VALUES (?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, articleId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[LikeDao] 点赞成功, userId=" + userId + ", articleId=" + articleId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[LikeDao] 点赞失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 取消点赞。从点赞表中删掉对应的记录。
     *
     * @param userId    用户 ID
     * @param articleId 文章 ID
     * @return 取消成功返回 true
     */
    public boolean removeLike(int userId, int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM article_like WHERE userId = ? AND articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, articleId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[LikeDao] 取消点赞成功, userId=" + userId + ", articleId=" + articleId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[LikeDao] 取消点赞失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 检查某个用户是否已经对某篇文章点过赞。
     *
     * @param userId    用户 ID
     * @param articleId 文章 ID
     * @return 已点赞返回 true，未点赞返回 false
     */
    public boolean isLiked(int userId, int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article_like WHERE userId = ? AND articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            pstmt.setInt(2, articleId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1) > 0;
            }
        } catch (SQLException e) {
            System.err.println("[LikeDao] 查询点赞状态失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return false;
    }

    /**
     * 统计某个用户一共给多少篇文章点过赞。
     *
     * @param userId 用户 ID
     * @return 点赞数量
     */
    public int countByUser(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article_like WHERE userId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[LikeDao] 统计用户点赞数失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 统计某个作者收到过多少点赞（不是点赞文章数，而是所有文章被点赞的总次数）。
     * 通过 JOIN article 表，找到该作者所有文章，再统计这些文章的点赞记录总数。
     *
     * @param authorId 作者的用户 ID
     * @return 收到的点赞总数
     */
    public int countReceivedByAuthor(int authorId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM article_like al JOIN article a ON al.articleId = a.id WHERE a.author_id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, authorId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[LikeDao] 统计作者收到的赞失败, authorId=" + authorId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 查出某个用户点赞过的所有文章，按点赞时间倒序排列。
     * 联表带出作者名和分类名，方便页面展示。
     *
     * @param userId 用户 ID
     * @return 点赞过的文章列表
     */
    public List<Article> listLikedArticles(int userId) {
        List<Article> articles = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT a.*, u.username as author_name, c.name as category_name FROM article a " +
                         "JOIN article_like al ON a.id = al.articleId " +
                         "LEFT JOIN user u ON a.author_id = u.id " +
                         "LEFT JOIN category c ON a.category_id = c.id " +
                         "WHERE al.userId = ? ORDER BY al.id DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, userId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Article article = new Article();
                article.setId(rs.getInt("id"));
                article.setTitle(rs.getString("title"));
                article.setContent(rs.getString("content"));
                article.setAuthorId(rs.getInt("author_id"));
                article.setAuthorName(rs.getString("author_name"));
                int categoryId = rs.getInt("category_id");
                article.setCategoryId(rs.wasNull() ? null : categoryId);
                article.setCategoryName(rs.getString("category_name"));
                article.setReadCount(rs.getInt("read_count"));
                article.setLikeCount(rs.getInt("likeCount"));
                article.setCreatedAt(rs.getTimestamp("created_at"));
                articles.add(article);
            }
        } catch (SQLException e) {
            System.err.println("[LikeDao] 查询用户点赞文章列表失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return articles;
    }
}
