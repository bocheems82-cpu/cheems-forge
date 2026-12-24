<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>

    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.5.16</version>
        <relativePath/>
    </parent>

    <groupId>__group__</groupId>
    <artifactId>__project__-parent</artifactId>
    <version>1.0.0-SNAPSHOT</version>
    <packaging>pom</packaging>
    <name>__project__</name>

    <properties>
        <java.version>17</java.version>
        <cola.version>5.0.0</cola.version>
    </properties>

    <modules>
        <module>__project__-client</module>
        <module>__project__-domain</module>
        <module>__project__-app</module>
        <module>__project__-adapter</module>
        <module>__project__-infrastructure</module>
        <module>start</module>
    </modules>

    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>__group__</groupId>
                <artifactId>__project__-client</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>__group__</groupId>
                <artifactId>__project__-domain</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>__group__</groupId>
                <artifactId>__project__-app</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>__group__</groupId>
                <artifactId>__project__-adapter</artifactId>
                <version>${project.version}</version>
            </dependency>
            <dependency>
                <groupId>__group__</groupId>
                <artifactId>__project__-infrastructure</artifactId>
                <version>${project.version}</version>
            </dependency>

            <dependency>
                <groupId>com.alibaba.cola</groupId>
                <artifactId>cola-components-bom</artifactId>
                <version>${cola.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
</project>
