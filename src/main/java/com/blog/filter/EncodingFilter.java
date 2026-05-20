package com.blog.filter;

import jakarta.servlet.*;
import jakarta.servlet.annotation.WebFilter;
import java.io.IOException;

/**
 * 全局编码过滤器。
 * 拦截所有请求（包括转发），统一把请求和响应的字符编码设成 UTF-8，
 * 这样就不用每个 Servlet 里都手动写一遍 setCharacterEncoding 了。
 * 简单说：一个过滤器，解决全站中文乱码问题。
 */
@WebFilter(urlPatterns = "/*", filterName = "encodingFilter",
           dispatcherTypes = {DispatcherType.REQUEST, DispatcherType.FORWARD})
public class EncodingFilter implements Filter {

    /**
     * 过滤器初始化：在应用启动时执行一次。
     * 这里只是打一行日志，确认过滤器已经加载了。
     */
    @Override
    public void init(FilterConfig filterConfig) throws ServletException {
        System.out.println(">>> [EncodingFilter] 编码过滤器初始化完成 <<<");
    }

    /**
     * 每次请求进来都会走这里。
     * 把请求和响应的编码都改成 UTF-8，然后放行给下一个过滤器（或目标 Servlet）。
     */
    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        chain.doFilter(request, response);
    }

    /**
     * 过滤器销毁：在应用关闭时执行一次。
     */
    @Override
    public void destroy() {
        System.out.println(">>> [EncodingFilter] 已销毁 <<<");
    }
}
