package com.blog.dao;

import com.blog.model.CommentImage;
import com.blog.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 评论图片 DAO —— 管理 comment_image 表。
 * 每条评论可以附带多张图片，这些图片单独存一张表里，
 * 通过 commentId 关联到对应的评论。sortOrder 控制图片的排列顺序。
 */
public class CommentImageDao {

    /**
     * 给某条评论添加一张图片，同时指定它的排序号。
     *
     * @param image 图片对象，包含评论ID、图片路径和排序号
     * @return 插入成功返回 true，失败返回 false
     */
    public boolean addImage(CommentImage image) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO comment_image (commentId, imagePath, sortOrder) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, image.getCommentId());
            pstmt.setString(2, image.getImagePath());
            pstmt.setInt(3, image.getSortOrder());
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[CommentImageDao] 新增评论图片成功, commentId=" + image.getCommentId());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[CommentImageDao] 新增评论图片失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 查出某条评论下的所有图片，按 sortOrder 升序排列。
     *
     * @param commentId 评论 ID
     * @return 图片列表
     */
    public List<CommentImage> listByComment(int commentId) {
        List<CommentImage> images = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM comment_image WHERE commentId = ? ORDER BY sortOrder";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, commentId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                CommentImage image = new CommentImage();
                image.setId(rs.getInt("id"));
                image.setCommentId(rs.getInt("commentId"));
                image.setImagePath(rs.getString("imagePath"));
                image.setSortOrder(rs.getInt("sortOrder"));
                images.add(image);
            }
        } catch (SQLException e) {
            System.err.println("[CommentImageDao] 查询评论图片失败, commentId=" + commentId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return images;
    }
}
