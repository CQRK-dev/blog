package com.blog.dao;

import com.blog.model.Comment;
import com.blog.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 评论 DAO —— 管理 comment 表。
 * 用户在文章下发表的评论都在这里处理，包括增删查。
 * 评论可以带图片（imagePath 字段），也可以纯文字。
 * getAllComments 能查出带文章标题的完整评论信息，方便后台管理。
 */
public class CommentDao {

    /**
     * 新增一条评论，评论时间由数据库自动填（NOW()）。
     *
     * @param comment 评论对象，包含文章ID、用户ID、内容和图片路径
     * @return 插入成功返回 true，失败返回 false
     */
    public boolean addComment(Comment comment) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO comment (articleId, userId, content, imagePath, commentTime) VALUES (?, ?, ?, ?, NOW())";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, comment.getArticleId());
            pstmt.setInt(2, comment.getUserId());
            pstmt.setString(3, comment.getContent());
            pstmt.setString(4, comment.getImagePath());
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[CommentDao] 新增评论成功, articleId=" + comment.getArticleId());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[CommentDao] 新增评论失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 新增评论并返回数据库自动生成的评论 ID。
     * 方便在插入评论后马上关联评论图片。
     *
     * @param comment 评论对象
     * @return 新增成功返回评论 ID，失败返回 -1
     */
    public int addCommentReturnId(Comment comment) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO comment (articleId, userId, content, imagePath, commentTime) VALUES (?, ?, ?, ?, NOW())";
            pstmt = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            pstmt.setInt(1, comment.getArticleId());
            pstmt.setInt(2, comment.getUserId());
            pstmt.setString(3, comment.getContent());
            pstmt.setString(4, comment.getImagePath());
            pstmt.executeUpdate();
            rs = pstmt.getGeneratedKeys();
            if (rs.next()) {
                int id = rs.getInt(1);
                System.out.println("[CommentDao] 新增评论成功，返回ID: " + id);
                return id;
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 新增评论失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return -1;
    }

    /**
     * 查出某篇文章下的所有评论，按时间倒序排列（最新的在上）。
     * 同时联表查出评论者的用户名。
     *
     * @param articleId 文章 ID
     * @return 评论列表
     */
    public List<Comment> listByArticle(int articleId) {
        List<Comment> comments = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT c.*, u.username FROM comment c " +
                         "LEFT JOIN user u ON c.userId = u.id " +
                         "WHERE c.articleId = ? " +
                         "ORDER BY c.commentTime DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Comment comment = new Comment();
                comment.setId(rs.getInt("id"));
                comment.setArticleId(rs.getInt("articleId"));
                comment.setUserId(rs.getInt("userId"));
                comment.setContent(rs.getString("content"));
                comment.setImagePath(rs.getString("imagePath"));
                comment.setCommentTime(rs.getTimestamp("commentTime"));
                comment.setUsername(rs.getString("username"));
                comments.add(comment);
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 查询文章评论失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return comments;
    }

    /**
     * 根据评论 ID 查找单条评论。
     *
     * @param commentId 评论 ID
     * @return 找到返回 Comment 对象，找不到返回 null
     */
    public Comment getCommentById(int commentId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM comment WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                Comment comment = new Comment();
                comment.setId(rs.getInt("id"));
                comment.setArticleId(rs.getInt("articleId"));
                comment.setUserId(rs.getInt("userId"));
                comment.setContent(rs.getString("content"));
                comment.setImagePath(rs.getString("imagePath"));
                comment.setCommentTime(rs.getTimestamp("commentTime"));
                return comment;
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 查询评论失败, commentId=" + commentId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return null;
    }

    /**
     * 根据评论 ID 删除一条评论。
     *
     * @param commentId 评论 ID
     * @return 删除成功返回 true
     */
    public boolean deleteComment(int commentId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM comment WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[CommentDao] 删除评论成功, commentId=" + commentId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[CommentDao] 删除评论失败, commentId=" + commentId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 删除某篇文章下的所有评论。
     *
     * @param articleId 文章 ID
     * @return 操作成功返回 true
     */
    public boolean deleteByArticle(int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM comment WHERE articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            return pstmt.executeUpdate() >= 0;
        } catch (SQLException e) {
            System.err.println("[CommentDao] 删除文章评论失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 查出全站所有评论，附带用户名和文章标题。
     * 主要用于后台管理页面，方便管理员查看所有评论。
     *
     * @return 带用户和文章信息的评论列表，按时间倒序排列
     */
    public List<Comment> getAllComments() {
        List<Comment> comments = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT c.*, u.username, a.title as article_title FROM comment c " +
                         "LEFT JOIN user u ON c.userId = u.id " +
                         "LEFT JOIN article a ON c.articleId = a.id " +
                         "ORDER BY c.commentTime DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Comment comment = new Comment();
                comment.setId(rs.getInt("id"));
                comment.setArticleId(rs.getInt("articleId"));
                comment.setUserId(rs.getInt("userId"));
                comment.setContent(rs.getString("content"));
                comment.setImagePath(rs.getString("imagePath"));
                comment.setCommentTime(rs.getTimestamp("commentTime"));
                comment.setUsername(rs.getString("username"));
                comment.setArticleTitle(rs.getString("article_title"));
                comments.add(comment);
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 查询全部评论失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return comments;
    }

    /**
     * 统计全站一共有多少条评论。
     *
     * @return 评论总数
     */
    public int countAll() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM comment";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 统计评论总数失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 分页获取某篇文章下的评论，按时间倒序。
     *
     * @param articleId 文章ID
     * @param offset    起始偏移量
     * @param limit     每页条数
     * @return 当前页评论列表
     */
    public List<Comment> findByArticlePage(int articleId, int offset, int limit) {
        List<Comment> comments = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT c.*, u.username FROM comment c " +
                         "LEFT JOIN user u ON c.userId = u.id " +
                         "WHERE c.articleId = ? " +
                         "ORDER BY c.commentTime DESC LIMIT ? OFFSET ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            pstmt.setInt(2, limit);
            pstmt.setInt(3, offset);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Comment comment = new Comment();
                comment.setId(rs.getInt("id"));
                comment.setArticleId(rs.getInt("articleId"));
                comment.setUserId(rs.getInt("userId"));
                comment.setContent(rs.getString("content"));
                comment.setImagePath(rs.getString("imagePath"));
                comment.setCommentTime(rs.getTimestamp("commentTime"));
                comment.setUsername(rs.getString("username"));
                // 加载评论的配图列表
                comment.setCommentImages(loadCommentImages(conn, comment.getId()));
                comments.add(comment);
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 分页查询评论失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return comments;
    }

    /** 加载某条评论的所有配图（从 comment_image 表） */
    private List<com.blog.model.CommentImage> loadCommentImages(Connection conn, int commentId) {
        List<com.blog.model.CommentImage> images = new ArrayList<>();
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            String sql = "SELECT * FROM comment_image WHERE commentId = ? ORDER BY sortOrder ASC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                com.blog.model.CommentImage img = new com.blog.model.CommentImage();
                img.setId(rs.getInt("id"));
                img.setCommentId(rs.getInt("commentId"));
                img.setImagePath(rs.getString("imagePath"));
                img.setSortOrder(rs.getInt("sortOrder"));
                images.add(img);
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 加载评论配图失败: " + e.getMessage());
        } finally {
            DBUtil.close(null, pstmt, rs);
        }
        return images;
    }

    /**
     * 统计某篇文章的评论总数。
     *
     * @param articleId 文章ID
     * @return 评论总数
     */
    public int countByArticle(int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM comment WHERE articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[CommentDao] 统计文章评论数失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 获取带文章信息的所有评论，本质就是 getAllComments 的别名。
     *
     * @return 带用户和文章信息的评论列表
     */
    public List<Comment> getAllWithArticleInfo() {
        return getAllComments();
    }
}
