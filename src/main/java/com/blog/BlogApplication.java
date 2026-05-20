package com.blog;

import org.apache.catalina.Context;
import org.apache.catalina.LifecycleException;
import org.apache.catalina.startup.Tomcat;
import org.apache.catalina.webresources.DirResourceSet;
import org.apache.catalina.webresources.StandardRoot;

import java.io.File;

/**
 * 博客系统的启动入口。
 * 说白了就是不用装 Tomcat，直接跑这个 main 方法就能把整个项目运行起来——
 * 因为它内嵌了一个 Tomcat，把 webapp 目录和编译后的 classes、jar 包都配好了。
 *
 * 跑起来后访问 http://localhost:8080 就能看到博客首页。
 */
public class BlogApplication {

    /**
     * 启动内嵌 Tomcat 并部署博客项目。
     * 做了这几件事：
     * 1) 创建一个 Tomcat 实例，端口设成 8080
     * 2) 把 src/main/webapp 目录挂载为 web 根目录
     * 3) 把 target/classes（编译后的字节码）和 WEB-INF/lib（依赖 jar 包）
     *    都挂到类路径里，这样 Servlet、Filter、Listener 才能被找到
     * 4) 启动 Tomcat，然后阻塞等待（保持运行）
     */
    public static void main(String[] args) throws LifecycleException {
        // 1. 指定 web 资源目录
        String webappDirLocation = "src/main/webapp/";
        Tomcat tomcat = new Tomcat();
        tomcat.setPort(8080);
        // 设置 URI 编码为 UTF-8，确保中文文件名（如"头像/xxx.jpg"）能正确传递
        tomcat.getConnector().setURIEncoding("UTF-8");

        // 2. 设置 Tomcat 工作目录（编译后的 JSP、临时文件等放这里）
        File workDir = new File("target/tomcat-work");
        workDir.mkdirs();
        tomcat.setBaseDir(workDir.getAbsolutePath());

        // 3. 挂载 webapp 目录
        Context context = tomcat.addWebapp("", new File(webappDirLocation).getAbsolutePath());
        context.setReloadable(true);

        // 4. 把编译后的 classes 和依赖 jar 挂进类路径
        // 关键：设置父类加载器为当前线程的上下文类加载器，这样 WebappClassLoader
        // 才能访问到 Maven 依赖中的 Jakarta Servlet API、MySQL 驱动、Commons IO 等 jar。
        // 如果不设置，new StandardRoot(context) 创建的资源树不包含 Maven 依赖，
        // Listener 会报 NoClassDefFoundError，整个 webapp 无法启动。
        context.setParentClassLoader(Thread.currentThread().getContextClassLoader());

        File classesDir = new File("target/classes");
        File libDir = new File("target/blog-1.0-SNAPSHOT/WEB-INF/lib");

        StandardRoot resources = new StandardRoot(context);

        if (classesDir.exists()) {
            resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/classes",
                    classesDir.getAbsolutePath(), "/"));
        }

        if (libDir.exists()) {
            resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/lib",
                    libDir.getAbsolutePath(), "/"));
        }

        // 也加一下手动放在 webapp/WEB-INF/lib 里的 jar（比如 mysql-connector）
        File webinfLibDir = new File(webappDirLocation + "WEB-INF/lib");
        if (webinfLibDir.exists()) {
            resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/lib",
                    webinfLibDir.getAbsolutePath(), "/"));
        }

        context.setResources(resources);

        // 5. 启动！
        tomcat.start();
        System.out.println("========================================");
        System.out.println("  博客系统启动成功!");
        System.out.println("  http://localhost:8080");
        System.out.println("========================================");

        // 6. 阻塞主线程，保持服务器运行
        tomcat.getServer().await();
    }
}
