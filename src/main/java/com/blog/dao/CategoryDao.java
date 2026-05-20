package com.blog.dao;

import com.blog.model.Category;
import com.blog.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * 分类 DAO —— 管理 category 表。
 * 文章的类别在这里维护，一个分类可以关联多篇文章。
 * 除了基本的增删改查之外，还能查出每个分类下面有多少篇文章。
 */
public class CategoryDao {

    /**
     * 查出所有分类，按 ID 升序排列。
     *
     * @return 分类列表
     */
    public List<Category> listAll() {
        List<Category> categories = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM category ORDER BY id ASC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Category category = new Category();
                category.setId(rs.getInt("id"));
                category.setName(rs.getString("name"));
                category.setDescription(rs.getString("description"));
                category.setCreatedAt(rs.getTimestamp("created_at"));
                categories.add(category);
            }
        } catch (SQLException e) {
            System.err.println("[CategoryDao] 查询分类列表失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return categories;
    }

    /**
     * 根据 ID 查找单个分类。
     *
     * @param id 分类 ID
     * @return 找到返回 Category 对象，找不到返回 null
     */
    public Category findById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM category WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                Category category = new Category();
                category.setId(rs.getInt("id"));
                category.setName(rs.getString("name"));
                category.setDescription(rs.getString("description"));
                category.setCreatedAt(rs.getTimestamp("created_at"));
                return category;
            }
        } catch (SQLException e) {
            System.err.println("[CategoryDao] 查询分类失败, id=" + id + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return null;
    }

    /**
     * 新增一个分类。如果没传创建时间，就默认用当前时间。
     *
     * @param category 要新增的分类对象
     */
    public void addCategory(Category category) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO category (name, description, created_at) VALUES (?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, category.getName());
            pstmt.setString(2, category.getDescription());
            pstmt.setTimestamp(3, category.getCreatedAt() != null ? category.getCreatedAt() : new Timestamp(System.currentTimeMillis()));
            pstmt.executeUpdate();
            System.out.println("[CategoryDao] 新增分类成功: " + category.getName());
        } catch (SQLException e) {
            System.err.println("[CategoryDao] 新增分类失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 更新分类的名称和描述。
     *
     * @param category 包含新数据的分类对象
     */
    public void updateCategory(Category category) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE category SET name = ?, description = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, category.getName());
            pstmt.setString(2, category.getDescription());
            pstmt.setInt(3, category.getId());
            pstmt.executeUpdate();
            System.out.println("[CategoryDao] 更新分类成功, id=" + category.getId());
        } catch (SQLException e) {
            System.err.println("[CategoryDao] 更新分类失败, id=" + category.getId() + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 查出所有分类，同时统计每个分类下面有多少篇文章。
     * 即使某个分类下没有文章，也会在列表里显示，文章数则为 0。
     *
     * 使用子查询而非 LEFT JOIN + GROUP BY 的原因：
     * MySQL 默认开启 ONLY_FULL_GROUP_BY 模式，SELECT c.* 配合 GROUP BY c.id
     * 在某些 MySQL 版本下会报错（认为 c.name、c.description 等非主键列
     * 不"函数依赖"于 GROUP BY 的列）。改为标量子查询彻底避免这个问题。
     *
     * @return 带有文章数量的分类列表
     */
    public List<Category> listAllWithArticleCount() {
        List<Category> categories = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT c.*, (SELECT COUNT(*) FROM article a WHERE a.category_id = c.id) as articleCount FROM category c ORDER BY c.id ASC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                Category category = new Category();
                category.setId(rs.getInt("id"));
                category.setName(rs.getString("name"));
                category.setDescription(rs.getString("description"));
                category.setCreatedAt(rs.getTimestamp("created_at"));
                category.setArticleCount(rs.getInt("articleCount"));
                categories.add(category);
            }
        } catch (SQLException e) {
            System.err.println("[CategoryDao] 查询分类及文章数失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return categories;
    }

    /**
     * 统计一共有多少个分类。
     *
     * @return 分类总数
     */
    public int countAll() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM category";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[CategoryDao] 统计分类总数失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }
}
