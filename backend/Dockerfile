# 第一阶段：构建阶段
FROM maven:3.8.5-openjdk-17 AS build
WORKDIR /app

# 复制pom.xml和所有源代码
COPY pom.xml .
COPY src ./src

# 构建应用
RUN mvn clean package -DskipTests

# 第二阶段：运行阶段
FROM openjdk:17.0.2-jdk-slim
WORKDIR /app

# 从构建阶段复制构建好的jar文件
COPY --from=build /app/target/demo-backend-1.0.0.jar app.jar

# 暴露端口
EXPOSE 8080

# 启动应用
ENTRYPOINT ["java", "-jar", "app.jar"]