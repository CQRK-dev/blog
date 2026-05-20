package com.blog.model;

import java.util.ArrayList;
import java.util.List;

/**
 * 【通用分页数据模型】
 *
 * 通俗理解：假设你有 25 篇文章，每页显示 12 篇，那么：
 *   - currentPage = 2    （你正在看第 2 页）
 *   - pageSize     = 12  （每页最多 12 条）
 *   - totalCount   = 25  （总共 25 篇文章）
 *   - totalPage    = 3   （25÷12=2.08，向上取整 = 3 页）
 *   - list         = [第 13~24 篇文章]  （当前页实际要显示的数据）
 *
 * 泛型 <T> 意味着这个类可以装任何类型的数据——装文章就是 PageBean<Article>，装评论就是 PageBean<Comment>。
 */
public class PageBean<T> {

    // 当前是第几页（从 1 开始）
    private int currentPage;

    // 每页最多显示多少条数据
    private int pageSize;

    // 数据库里一共有多少条记录（所有页加起来的总数）
    private int totalCount;

    // 总共能分多少页（根据 totalCount 和 pageSize 算出来的）
    private int totalPage;

    // 当前这一页要显示的数据列表（比如第 2 页的 12 篇文章）
    private List<T> list;

    // 空构造，给框架用
    public PageBean() {}

    /**
     * 创建分页对象时直接传入所有参数，自动算出总页数。
     * 比如：new PageBean<>(2, 12, 25, articleList) 就会算出 totalPage = 3
     */
    public PageBean(int currentPage, int pageSize, int totalCount, List<T> list) {
        this.currentPage = currentPage;
        this.pageSize = pageSize;
        this.totalCount = totalCount;
        // 关键公式：总页数 = (总数 + 每页大小 - 1) / 每页大小
        // 比如 (25 + 12 - 1) / 12 = 36 / 12 = 3 页
        this.totalPage = (totalCount + pageSize - 1) / pageSize;
        this.list = list;
    }

    // ==================== Getter / Setter ====================

    public int getCurrentPage() { return currentPage; }
    public void setCurrentPage(int currentPage) { this.currentPage = currentPage; }

    public int getPageSize() { return pageSize; }
    public void setPageSize(int pageSize) { this.pageSize = pageSize; }

    public int getTotalCount() { return totalCount; }
    public void setTotalCount(int totalCount) { this.totalCount = totalCount; }

    public int getTotalPage() { return totalPage; }
    public void setTotalPage(int totalPage) { this.totalPage = totalPage; }

    public List<T> getList() { return list; }
    public void setList(List<T> list) { this.list = list; }

    /**
     * 判断当前是不是第一页——如果是，前端"首页"和"上一页"按钮就该置灰了。
     */
    public boolean isFirstPage() { return currentPage <= 1; }

    /**
     * 判断当前是不是最后一页——如果是，前端"下一页"和"末页"按钮就该置灰了。
     */
    public boolean isLastPage() { return currentPage >= totalPage; }

    /**
     * 【计算要显示的页码列表】
     *
     * 返回一个整数列表，前端直接遍历它来渲染页码按钮：
     *   - 正数表示页码（如 1, 2, 3）
     *   - -1 表示省略号（前端渲染成 "..."）
     *
     * 举例：总 15 页，当前第 8 页 → 返回 [1, -1, 6, 7, 8, 9, 10, -1, 15]
     *       前端显示效果：1 ... 6 7 8 9 10 ... 15
     */
    public List<Integer> getPageNumbers() {
        List<Integer> pages = new ArrayList<>();
        // 总页数不超过 7 页时，全部显示，不需要省略号
        if (totalPage <= 7) {
            for (int i = 1; i <= totalPage; i++) pages.add(i);
        } else {
            // 总页数多于 7 页时，使用省略号逻辑
            pages.add(1);  // 第一页永远显示
            // 当前页离第 1 页太远（超过 4 页），左边加省略号
            if (currentPage > 4) pages.add(-1);

            // 中间区域：当前页的前后各两页
            int start = Math.max(2, currentPage - 2);
            int end = Math.min(totalPage - 1, currentPage + 2);
            for (int i = start; i <= end; i++) pages.add(i);

            // 当前页离最后一页太远，右边加省略号
            if (currentPage < totalPage - 3) pages.add(-1);
            pages.add(totalPage);  // 最后一页永远显示
        }
        return pages;
    }
}
