package com.blog.dao;

import com.blog.model.User;
import com.blog.util.DBUtil;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 用户 DAO —— 管理 user 表。
 * 用户注册、登录查询、信息更新、头像上传、密码修改、账号删除都在这里。
 * 删除用户时会用事务把该用户的收藏、点赞、评论等关联数据一起清理掉。
 * 角色字段默认值是 "user"，管理员身份由 role 字段控制。
 */
public class UserDao {

    /**
     * 注册新用户。角色默认是 "user"，除非传了具体的角色值。
     *
     * @param user 要注册的用户对象
     * @return 注册成功返回 true，失败返回 false
     */
    public boolean addUser(User user) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "INSERT INTO user (username, password, email, role) VALUES (?, ?, ?, ?)";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword());
            pstmt.setString(3, user.getEmail());
            pstmt.setString(4, user.getRole() != null ? user.getRole() : "user");
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[UserDao] 注册用户成功: " + user.getUsername());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[UserDao] 注册用户失败: " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 根据用户名查找用户。登录时用这个方法来查用户是否存在。
     * 查到后会把密码字段打印出来方便调试（生产环境建议删掉这行日志）。
     *
     * @param username 用户名
     * @return 找到返回 User 对象，找不到返回 null
     */
    public User findByUsername(String username) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM user WHERE username = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, username);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                User user = extractUser(rs);
                System.out.println("[UserDao] 查询到用户: " + username + " | password字段=" + user.getPassword());
                return user;
            }
            System.out.println("[UserDao] 未找到用户: " + username);
            return null;
        } catch (SQLException e) {
            System.err.println("[UserDao] 查询用户异常: " + e.getMessage());
            e.printStackTrace();
            return null;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }

    /**
     * 根据用户 ID 查找用户。
     *
     * @param id 用户 ID
     * @return 找到返回 User 对象，找不到返回 null
     */
    public User findById(int id) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM user WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setInt(1, id);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return extractUser(rs);
            }
            return null;
        } catch (SQLException e) {
            System.err.println("[UserDao] 查询用户失败, id=" + id + ": " + e.getMessage());
            e.printStackTrace();
            return null;
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
    }

    /**
     * 更新用户的头像路径。
     *
     * @param userId     用户 ID
     * @param avatarPath 头像文件的路径
     * @return 更新成功返回 true
     */
    public boolean updateAvatar(int userId, String avatarPath) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE user SET avatar_path = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, avatarPath);
            pstmt.setInt(2, userId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[UserDao] 更新头像成功, userId=" + userId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[UserDao] 更新头像失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 更新用户的个人信息（用户名、邮箱、角色）。
     *
     * @param user 包含新数据的用户对象
     * @return 更新成功返回 true
     */
    public boolean updateUser(User user) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE user SET username = ?, email = ?, role = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getEmail());
            pstmt.setString(3, user.getRole());
            pstmt.setInt(4, user.getId());
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[UserDao] 更新用户信息成功, userId=" + user.getId());
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[UserDao] 更新用户信息失败, userId=" + user.getId() + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 修改用户密码。通常在个人设置或重置密码时调用。
     *
     * @param userId   用户 ID
     * @param password 新密码（建议在调用前先加密）
     * @return 修改成功返回 true
     */
    public boolean updatePassword(int userId, String password) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "UPDATE user SET password = ? WHERE id = ?";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, password);
            pstmt.setInt(2, userId);
            boolean success = pstmt.executeUpdate() > 0;
            if (success) {
                System.out.println("[UserDao] 修改密码成功, userId=" + userId);
            }
            return success;
        } catch (SQLException e) {
            System.err.println("[UserDao] 修改密码失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 删除用户账号。为了防止留下孤儿数据，会先把该用户的收藏、点赞、评论全部删掉，
     * 最后再删用户本身。整个过程在一个事务里完成，中间任何一步出问题都会回滚。
     *
     * @param userId 要删除的用户 ID
     * @return 删除成功返回 true
     */
    public boolean deleteUser(int userId) {
        Connection conn = null;
        PreparedStatement pstmt = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false);
            try {
                pstmt = conn.prepareStatement("DELETE FROM article_favorite WHERE userId = ?");
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM article_like WHERE userId = ?");
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM comment WHERE userId = ?");
                pstmt.setInt(1, userId);
                pstmt.executeUpdate();
                pstmt.close();

                pstmt = conn.prepareStatement("DELETE FROM user WHERE id = ?");
                pstmt.setInt(1, userId);
                int result = pstmt.executeUpdate();

                conn.commit();
                if (result > 0) {
                    System.out.println("[UserDao] 删除用户成功, userId=" + userId);
                }
                return result > 0;
            } catch (SQLException e) {
                conn.rollback();
                System.err.println("[UserDao] 删除用户事务回滚, userId=" + userId + ": " + e.getMessage());
                throw e;
            }
        } catch (SQLException e) {
            System.err.println("[UserDao] 删除用户失败, userId=" + userId + ": " + e.getMessage());
            e.printStackTrace();
            return false;
        } finally {
            DBUtil.close(conn, pstmt);
        }
    }

    /**
     * 查出所有用户，按创建时间倒序排列（最新注册的在最前面）。
     *
     * @return 用户列表
     */
    public List<User> getAllUsers() {
        List<User> users = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM user ORDER BY created_at DESC";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                users.add(extractUser(rs));
            }
        } catch (SQLException e) {
            System.err.println("[UserDao] 查询全部用户失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return users;
    }

    /**
     * 根据角色筛选用户，比如只查管理员或只查普通用户。
     *
     * @param role 角色名称（如 "admin"、"user"）
     * @return 该角色的用户列表
     */
    public List<User> getUsersByRole(String role) {
        List<User> users = new ArrayList<>();
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT * FROM user WHERE role = ? ORDER BY created_at DESC";
            pstmt = conn.prepareStatement(sql);
            pstmt.setString(1, role);
            rs = pstmt.executeQuery();
            while (rs.next()) {
                users.add(extractUser(rs));
            }
        } catch (SQLException e) {
            System.err.println("[UserDao] 按角色查询用户失败, role=" + role + ": " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return users;
    }

    /**
     * 统计一共有多少个注册用户。
     *
     * @return 用户总数
     */
    public int countUsers() {
        Connection conn = null;
        PreparedStatement pstmt = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            String sql = "SELECT COUNT(*) FROM user";
            pstmt = conn.prepareStatement(sql);
            rs = pstmt.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            System.err.println("[UserDao] 统计用户总数失败: " + e.getMessage());
            e.printStackTrace();
        } finally {
            DBUtil.close(conn, pstmt, rs);
        }
        return 0;
    }

    /**
     * 统计用户总数，跟 countUsers 一样，就是个别名。
     * 保留这个方法是为了跟其他 DAO 的命名风格统一（都有 countAll）。
     *
     * @return 用户总数
     */
    public int countAll() {
        return countUsers();
    }

    /**
     * 从 ResultSet 的当前行中提取数据，组装成一个 User 对象。
     * 这只在 DAO 内部用，所以是 private。
     *
     * @param rs 数据库查询结果集
     * @return 组装好的 User 对象
     * @throws SQLException 读取数据出错时抛出
     */
    private User extractUser(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setEmail(rs.getString("email"));
        user.setAvatarPath(rs.getString("avatar_path"));
        user.setRole(rs.getString("role"));
        user.setCreatedAt(rs.getTimestamp("created_at"));
        return user;
    }
}
