package com.blog.model;

import java.sql.Timestamp;

/*
 * 分类模型 —— 文章的归属分类，比如"技术笔记"、"生活随笔"。
 * articleCount 是统计字段，不存数据库，查分类列表的时候顺手算出来。
 */
public class Category {

    /*
     * 分类ID，数据库自增主键
     */
    private int id;

    /*
     * 分类名称，比如"Java"、"前端"
     */
    private String name;

    /*
     * 分类简介，一段简单的文字说明
     */
    private String description;

    /*
     * 分类创建时间
     */
    private Timestamp createdAt;

    /*
     * 该分类下的文章数量，只给前端显示用，不存数据库
     */
    private int articleCount;

    /*
     * 无参构造，给框架用
     */
    public Category() {}

    /*
     * 新建分类时用的构造，只需提供名称和简介
     */
    public Category(String name, String description) {
        this.name = name;
        this.description = description;
    }

    public int getId() { return id; }
    public void setId(int id) { this.id = id; }

    public String getName() { return name; }
    public void setName(String name) { this.name = name; }

    public String getDescription() { return description; }
    public void setDescription(String description) { this.description = description; }

    public Timestamp getCreatedAt() { return createdAt; }
    public void setCreatedAt(Timestamp createdAt) { this.createdAt = createdAt; }

    public int getArticleCount() { return articleCount; }
    public void setArticleCount(int articleCount) { this.articleCount = articleCount; }
}
