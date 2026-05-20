package com.blog.model;

/*
 * 文章配图模型 —— 一篇文章可以上传多张图片，每张图片对应一条记录。
 * 图片按 sortOrder 从小到大排序显示。
 */
public class ArticleImage {

    /*
     * 图片记录ID，数据库自增主键
     */
    private int id;

    /*
     * 所属文章的ID，对应 article 表的主键
     */
    private int articleId;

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
    public ArticleImage() {}

    /*
     * 创建一个文章配图记录
     */
    public ArticleImage(int articleId, String imagePath, int sortOrder) {
        this.articleId = articleId;
        this.imagePath = imagePath;
        this.sortOrder = sortOrder;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public int getArticleId() { return articleId; }
    public void setArticleId(int articleId) { this.articleId = articleId; }

    public String getImagePath() { return imagePath; }
    public void setImagePath(String imagePath) { this.imagePath = imagePath; }

    public int getSortOrder() { return sortOrder; }
    public void setSortOrder(int sortOrder) { this.sortOrder = sortOrder; }
}
