package com.blog.model;

/*
 * 评论配图模型 —— 一条评论可以上传多张图片，每张图片对应一条记录。
 * 和 ArticleImage 类似，按 sortOrder 排序。
 */
public class CommentImage {

    /*
     * 图片记录ID，数据库自增主键
     */
    private int id;

    /*
     * 所属评论的ID，对应 comment 表的主键
     */
    private int commentId;

    /*
     * 图片在服务器上的存储路径
     */
    private String imagePath;

    /*
     * 排序序号，数字越小越靠前
     */
    private int sortOrder;

    /*
     * 无参构造，给框架用
     */
    public CommentImage() {}

    /*
     * 创建一个评论配图记录
     */
    public CommentImage(int commentId, String imagePath, int sortOrder) {
        this.commentId = commentId;
        this.imagePath = imagePath;
        this.sortOrder = sortOrder;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getCommentId() { return commentId; }
    public void setCommentId(int commentId) { this.commentId = commentId; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public int getSortOrder() { return sortOrder; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
}
