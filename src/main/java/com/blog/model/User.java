package com.blog.model;

import java.sql.Timestamp;

/*
 * 用户模型 —— 代表博客系统的一个注册用户。
 * 角色分三种：admin（管理员）、moderator（版主）、user（普通用户）。
 * isAdmin() 方法会把管理员和版主都算作"有管理权限"的角色。
 */
public class User {

    /*
     * 用户ID，数据库自增主键
     */
    private int id;

    /*
     * 用户名，登录时用
     */
    private String username;

    /*
     * 密码，存的是加密后的密文，不存明文
     */
    private String password;

    /*
     * 邮箱地址
     */
    private String email;

    /*
     * 头像图片在服务器上的存储路径
     */
    private String avatarPath;

    /*
     * 用户角色，可选值：admin / moderator / user
     */
    private String role;

    /*
     * 账号创建时间
     */
    private Timestamp createdAt;

    /*
     * 无参构造，给框架用
     */
    public User() {}

    /*
     * 注册用户时用的简单构造，只需提供用户名和密码
     */
    public User(String username, String password) {
        this.username = username;
        this.password = password;
    }

    /*
     * 注册用户时用的完整构造，同时提供用户名、密码和邮箱
     */
    public User(String username, String password, String email) {
        this.username = username;
        this.password = password;
        this.email = email;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getPassword() { return password; }
    public void setPassword(String password) { this.password = password; }

    public String getEmail() { return email; }
    public void setEmail(String email) { this.email = email; }

    public String getAvatarPath() { return avatarPath; }
    public void setAvatarPath(String avatarPath) { this.avatarPath = avatarPath; }

    public String getRole() { return role; }
    public void setRole(String role) { this.role = role; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    /*
     * 判断当前用户是否有管理权限（管理员或版主都算）
     */
    public boolean isAdmin() {
        return "admin".equals(role) || "moderator".equals(role);
    }

    /*
     * 判断当前用户是不是超级管理员（只有 admin 才算）
     */
    public boolean isSuperAdmin() {
        return "admin".equals(role);
    }

    /*
     * 一键设置用户为管理员或普通用户，方便后台操作
     */
    public void setAdmin(boolean admin) {
        this.role = admin ? "admin" : "user";
    }
}
