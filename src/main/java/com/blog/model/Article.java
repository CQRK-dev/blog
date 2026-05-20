package com.blog.model;

import java.sql.Timestamp;

/*
 * 文章模型 —— 代表博客里的一篇文章。
 * 每篇文章有一个作者、一个分类（可以没有），以及阅读量、评论数、点赞数等统计信息。
 * 为了方便前端显示，还额外存了作者名和分类名（这两个字段不存数据库，查出来的时候直接填上）。
 */
public class Article {

    /*
     * 文章ID，数据库自增主键
     */
    private int id;

    /*
     * 文章标题
     */
    private String title;

    /*
     * 文章正文内容（富文本/HTML）
     */
    private String content;

    /*
     * 作者的用户ID，对应 user 表的主键
     */
    private int authorId;

    /*
     * 所属分类的ID，可以为空（文章可以不选分类）
     */
    private Integer categoryId;

    /*
     * 阅读次数，每有人点开文章就加 1
     */
    private int readCount;

    /*
     * 评论总数
     */
    private int commentCount;

    /*
     * 点赞数
     */
    private int likeCount;

    /*
     * 文章创建时间
     */
    private Timestamp createdAt;

    /*
     * 文章最后更新时间
     */
    private Timestamp updatedAt;

    /*
     * 作者的用户名，只给前端用，不存数据库
     */
    private String authorName;

    /*
     * 分类名称，只给前端用，不存数据库
     */
    private String categoryName;

    /*
     * 无参构造，给框架用（比如 MyBatis 映射、JSON 反序列化等）
     */
    public Article() {}

    /*
     * 创建文章时用的构造，自动把阅读量初始化为 0
     */
    public Article(String title, String content, int authorId, Integer categoryId) {
        this.title = title;
        this.content = content;
        this.authorId = authorId;
        this.categoryId = categoryId;
        this.readCount = 0;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public int getAuthorId() { return authorId; }
    public void setAuthorId(int authorId) { this.authorId = authorId; }

    public Integer getCategoryId() { return categoryId; }
    public void setCategoryId(Integer categoryId) { this.categoryId = categoryId; }

    public int getReadCount() { return readCount; }
    public void setReadCount(int readCount) { this.readCount = readCount; }

    public int getCommentCount() { return commentCount; }
    public void setCommentCount(int commentCount) { this.commentCount = commentCount; }

    public int getLikeCount() { return likeCount; }
    public void setLikeCount(int likeCount) { this.likeCount = likeCount; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public Timestamp getUpdatedAt() { return updatedAt; }
    public void setUpdatedAt(Timestamp updatedAt) { this.updatedAt = updatedAt; }

    public String getAuthorName() { return authorName; }
    public void setAuthorName(String authorName) { this.authorName = authorName; }

    public String getCategoryName() { return categoryName; }
    public void setCategoryName(String categoryName) { this.categoryName = categoryName; }
}
