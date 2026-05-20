package com.blog.dao;

import com.blog.model.ArticleImage;
import com.blog.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 文章图片 DAO —— 管理 article_image 表。
 * 每篇文章可以上传多张配图，这些配图单独存一张表里，
 * 通过 articleId 关联到对应的文章。sortOrder 控制图片的排列顺序。
 */
public class ArticleImageDao {

    /**
     * 给某篇文章添加一张图片，同时指定它在文章里的排列顺序。
     *
     * @param image 图片对象，包含文章ID、图片路径和排序号
     * @return 插入成功返回 true，失败返回 false
     */
    public boolean addImage(ArticleImage image) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO article_image (articleId, imagePath, sortOrder) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, image.getArticleId());
            pstmt.setString(2, image.getImagePath());
            pstmt.setInt(3, image.getSortOrder());
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[ArticleImageDao] 新增文章图片成功, articleId=" + image.getArticleId());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[ArticleImageDao] 新增文章图片失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 查出某篇文章的全部配图，按 sortOrder 升序排列（数字小的在前面）。
     *
     * @param articleId 文章 ID
     * @return 图片列表
     */
    public List<ArticleImage> listByArticle(int articleId) {
        List<ArticleImage> images = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM article_image WHERE articleId = ? ORDER BY sortOrder";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                ArticleImage image = new ArticleImage();
                image.setId(rs.getInt("id"));
                image.setArticleId(rs.getInt("articleId"));
                image.setImagePath(rs.getString("imagePath"));
                image.setSortOrder(rs.getInt("sortOrder"));
                images.add(image);
            }
        } catch (SQLException e) {
            System.err.println("[ArticleImageDao] 查询文章图片失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return images;
    }

    /**
     * 获取某篇文章的第一张图片（sortOrder 最小的那张）。
     * 通常用来做文章列表的封面图。
     *
     * @param articleId 文章 ID
     * @return 第一张图片对象，如果没有图片则返回 null
     */
    public ArticleImage getFirstImage(int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM article_image WHERE articleId = ? ORDER BY sortOrder LIMIT 1";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                ArticleImage image = new ArticleImage();
                image.setId(rs.getInt("id"));
                image.setArticleId(rs.getInt("articleId"));
                image.setImagePath(rs.getString("imagePath"));
                image.setSortOrder(rs.getInt("sortOrder"));
                return image;
            }
        } catch (SQLException e) {
            System.err.println("[ArticleImageDao] 查询文章首图失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return null;
    }

    /**
     * 根据图片 ID 查找单张图片的信息。
     *
     * @param id 图片 ID
     * @return 找到返回 ArticleImage 对象，找不到返回 null
     */
    public ArticleImage getById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM article_image WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                ArticleImage image = new ArticleImage();
                image.setId(rs.getInt("id"));
                image.setArticleId(rs.getInt("articleId"));
                image.setImagePath(rs.getString("imagePath"));
                image.setSortOrder(rs.getInt("sortOrder"));
                return image;
            }
        } catch (SQLException e) {
            System.err.println("[ArticleImageDao] 查询图片失败, id=" + id + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return null;
    }

    /**
     * 根据图片 ID 删除单张图片。
     *
     * @param id 图片 ID
     * @return 删除成功返回 true
     */
    public boolean deleteById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM article_image WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[ArticleImageDao] 删除图片成功, id=" + id);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[ArticleImageDao] 删除图片失败, id=" + id + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 删除某篇文章下的所有图片。
     * 一般在编辑文章时，先把旧图片全删掉，再重新上传。
     *
     * @param articleId 文章 ID
     * @return 操作成功返回 true（没有图片要删也算成功）
     */
    public boolean deleteByArticle(int articleId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "DELETE FROM article_image WHERE articleId = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, articleId);
            boolean success = pstmt.executeUpdate() >= 0;
            if (success) {
                System.out.println("[ArticleImageDao] 删除文章全部图片成功, articleId=" + articleId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[ArticleImageDao] 删除文章全部图片失败, articleId=" + articleId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }
}
