package com.blog.model;

import java.sql.Timestamp;
import java.util.List;

/*
 * 评论模型 —— 用户在文章下面发表的评论。
 * 每条评论属于一篇文章，由一个用户发出。评论可以带一张图，也可以带多张（通过 commentImages 列表）。
 * 为了方便前端展示，额外存了用户名和文章标题（不存数据库）。
 */
public class Comment {

    /*
     * 评论ID，数据库自增主键
     */
    private int id;

    /*
     * 被评论的文章ID，对应 article 表的主键
     */
    private int articleId;

    /*
     * 评论人的用户ID，对应 user 表的主键
     */
    private int userId;

    /*
     * 评论的文本内容
     */
    private String content;

    /*
     * 评论中附带的图片路径（单图场景，老字段保留兼容）
     */
    private String imagePath;

    /*
     * 评论时间
     */
    private Timestamp commentTime;

    /*
     * 评论记录创建时间
     */
    private Timestamp createdAt;

    /*
     * 评论人的用户名，只给前端用，不存数据库
     */
    private String username;

    /*
     * 被评论的文章标题，只给前端用，不存数据库
     */
    private String articleTitle;

    /*
     * 评论的多张配图列表，只给前端用，不存数据库
     */
    private List<CommentImage> commentImages;

    /*
     * 无参构造，给框架用
     */
    public Comment() {}

    /*
     * 发表评论时用的构造，只需提供文章ID、用户ID和评论内容
     */
    public Comment(int articleId, int userId, String content) {
        this.articleId = articleId;
        this.userId = userId;
        this.content = content;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getArticleId() { return articleId; }
    public void setArticleId(int articleId) { this.articleId = articleId; }

    public int getUserId() { return userId; }
    public void setUserId(int userId) { this.userId = userId; }

    public String getContent() { return content; }
    public void setContent(String content) { this.content = content; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public Timestamp getCommentTime() { return commentTime; }
    public void setCommentTime(Timestamp commentTime) { this.commentTime = commentTime; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public String getUsername() { return username; }
    public void setUsername(String username) { this.username = username; }

    public String getArticleTitle() { return articleTitle; }
    public void setArticleTitle(String articleTitle) { this.articleTitle = articleTitle; }

    public List<CommentImage> getCommentImages() { return commentImages; }
    public void setCommentImages(List<CommentImage> commentImages) { this.commentImages = commentImages; }
}
