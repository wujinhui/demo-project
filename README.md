# 前后端分离应用部署指南

本指南将详细介绍如何在腾讯云Linux CentOS Stream 9服务器上部署一个前后端分离的应用。

## 技术栈

- **后端**: Java 17 + Spring Boot 3 + MySQL + Spring Security + JWT
- **前端**: React 18 + React Router + Axios + Bootstrap
- **容器化**: Docker + Docker Compose
- **服务器**: 腾讯云 Linux CentOS Stream 9

## 项目结构

```
DemoProject/
├── backend/                  # Java后端应用
│   ├── src/                  # 后端源代码
│   ├── pom.xml               # Maven依赖配置
│   └── Dockerfile            # 后端Docker配置
├── frontend/                 # React前端应用
│   ├── src/                  # 前端源代码
│   ├── public/               # 静态资源
│   ├── package.json          # npm依赖配置
│   ├── nginx.conf            # Nginx配置
│   └── Dockerfile            # 前端Docker配置
├── docker-compose.yml        # Docker Compose配置
├── deploy.sh                 # 部署脚本
└── README.md                 # 部署文档
```

## 服务器准备

### 1. 腾讯云服务器购买

1. 登录腾讯云控制台
2. 选择「云服务器CVM」
3. 创建实例，选择：
   - 地域：根据用户访问区域选择
   - 镜像：CentOS Stream 9
   - 实例配置：建议至少2核4G内存
   - 存储：建议40GB SSD
   - 网络：选择默认VPC，开启公网IP
   - 安全组：开放80、443、8080、22端口

### 2. 服务器连接

使用SSH工具连接服务器：

```bash
ssh root@服务器公网IP
```

## 环境搭建

### 1. 更新系统

```bash
sudo dnf update -y
```

### 2. 安装必要依赖

```bash
sudo dnf install -y git wget curl
```

### 3. 安装Docker

#### 方法一：使用官方源（推荐，但可能在国内访问不稳定）

```bash
# 添加Docker仓库
sudo dnf config-manager --add-repo=https://download.docker.com/linux/centos/docker-ce.repo

# 安装Docker
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 启动Docker服务
sudo systemctl start docker

# 设置Docker开机自启
sudo systemctl enable docker

# 验证Docker安装
docker --version
```

#### 方法二：使用国内镜像源（推荐国内用户使用，解决SSL连接错误）

```bash
# 使用阿里云Docker镜像源
sudo dnf config-manager --add-repo=http://mirrors.aliyun.com/docker-ce/linux/centos/docker-ce.repo

# 安装Docker
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# 启动Docker服务
sudo systemctl start docker

# 设置Docker开机自启
sudo systemctl enable docker

# 验证Docker安装
docker --version
```

### 4. 安装Docker Compose

```bash
# 下载Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.3/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

# 设置执行权限
sudo chmod +x /usr/local/bin/docker-compose

# 验证Docker Compose安装
docker-compose --version
```

## 应用部署

### 1. 上传项目代码

#### 方法一：使用GitHub管理代码（推荐）

如果您选择使用GitHub管理代码，请按照以下步骤操作：

##### 1.1 注册GitHub账号

- 访问GitHub官网：https://github.com/
- 点击"Sign up"按钮注册账号
- 完成邮箱验证和个人信息设置

##### 1.2 创建新仓库

1. 登录GitHub后，点击右上角的"+"号，选择"New repository"
2. 填写仓库信息：
   - **Repository name**: 输入仓库名称（如：demo-project）
   - **Description**: （可选）输入仓库描述
   - **Visibility**: 选择"Public"或"Private"
   - 勾选"Add a README file"（可选）
   - 点击"Create repository"按钮

##### 1.3 初始化本地Git仓库

在本地计算机上的DemoProject目录中执行以下命令：

```bash
# 进入项目目录
cd DemoProject

# 初始化Git仓库
git init

# 配置Git用户信息（使用您的GitHub账号信息）
git config --global user.name "wujinhui"
git config --global user.email "1798637834@qq.com"

# 添加所有文件到暂存区
git add .

# 提交代码
git commit -m "Initial commit"
```

##### 1.4 关联远程仓库并推送代码

```bash
# 关联GitHub仓库（替换为您的仓库地址）
git remote add origin https://github.com/yourusername/demo-project.git

# 推送代码到GitHub
git push -u origin main
```

注意：如果推送失败，可能需要先将远程仓库的README文件拉取下来：
```bash
git pull origin main --allow-unrelated-histories
```

##### 1.5 在服务器上克隆仓库

```bash
# 在服务器上克隆GitHub仓库
git clone https://github.com/yourusername/demo-project.git

# 进入项目目录
cd demo-project
```

#### 方法二：使用SCP上传（适用于没有GitHub的用户）

如果您没有GitHub账号或不想使用Git，可以直接使用SCP命令将项目文件上传到服务器：

1. **在本地计算机上**：
   ```bash
   # Windows系统可以使用PowerShell或安装Git Bash
   scp -r DemoProject root@服务器公网IP:/root/
   ```

   注意：
   - 如果您使用的是Windows系统且没有安装SCP客户端，可以使用WinSCP等图形化工具
   - 确保本地计算机上有完整的DemoProject文件夹

2. **使用WinSCP上传（Windows用户推荐）**：
   - 下载并安装WinSCP：https://winscp.net/eng/download.php
   - 打开WinSCP，输入服务器公网IP、用户名（root）和密码
   - 在左侧浏览本地的DemoProject文件夹
   - 在右侧浏览服务器的/root/目录
   - 将DemoProject文件夹拖放到右侧服务器目录中

### 2. 进入项目目录

无论您使用哪种上传方法，上传完成后都需要进入项目目录：

```bash
cd /root/DemoProject
```

### 3. 配置环境变量

编辑`docker-compose.yml`文件，根据实际情况修改配置：

```bash
# 使用vim编辑器
vim docker-compose.yml
# 或使用nano编辑器（更简单）
nano docker-compose.yml
```

主要配置项说明：

| 配置项 | 默认值 | 说明 |
|--------|--------|------|
| MYSQL_ROOT_PASSWORD | rootpassword | MySQL根用户密码，建议修改 |
| MYSQL_USER | demo_user | 应用使用的MySQL用户名 |
| MYSQL_PASSWORD | demo_password | 应用使用的MySQL密码，建议修改 |
| JWT_SECRET | your_jwt_secret_key_here | JWT令牌密钥，建议修改为复杂字符串 |
| JWT_EXPIRATION_MS | 86400000 | JWT令牌过期时间（毫秒），默认24小时 |

修改示例：

```yaml
environment:
  MYSQL_ROOT_PASSWORD: your_secure_root_password  # 修改为您的安全密码
  MYSQL_DATABASE: demo_db
  MYSQL_USER: demo_user
  MYSQL_PASSWORD: your_secure_password  # 修改为您的安全密码
```

```yaml
environment:
  SPRING_DATASOURCE_URL: jdbc:mysql://db:3306/demo_db?useSSL=false&serverTimezone=UTC&allowPublicKeyRetrieval=true
  SPRING_DATASOURCE_USERNAME: demo_user
  SPRING_DATASOURCE_PASSWORD: your_secure_password  # 与上面的MYSQL_PASSWORD保持一致
  JWT_SECRET: your_complex_jwt_secret_key_123456  # 修改为复杂的随机字符串
  JWT_EXPIRATION_MS: 86400000
```

保存文件：
- 使用vim：按`Esc`键，然后输入`:wq`并按`Enter`
- 使用nano：按`Ctrl+O`保存，然后按`Ctrl+X`退出

### 4. 构建并启动Docker容器

```bash
# 使用Docker Compose构建并启动
# 旧版本Docker Compose
docker-compose up -d
# 新版本Docker
docker compose up -d
```

此命令会：
1. 构建前端和后端的Docker镜像
2. 创建并启动MySQL、后端和前端容器
3. 配置网络连接

首次构建可能需要一些时间，因为需要下载依赖和构建镜像。

### 5. 查看容器状态

```bash
# 旧版本
 docker-compose ps
# 新版本
 docker compose ps
```

正常情况下，所有容器的状态都应该是"Up"。如果有容器状态异常，可以查看日志进行排查：

```bash
# 查看特定容器日志
# 旧版本
 docker-compose logs -f backend
# 新版本
 docker compose logs -f backend
```

## 应用测试

### 1. 访问前端应用

在浏览器中访问：`http://服务器公网IP`

### 2. 访问后端API

- 公共接口：`http://服务器公网IP:8080/api/all`
- 登录接口：`http://服务器公网IP:8080/api/auth/login`
- 注册接口：`http://服务器公网IP:8080/api/auth/register`

### 3. 测试功能

1. 注册新用户
2. 登录系统
3. 访问受保护的页面和API

## 日志管理

### 1. 查看容器日志

```bash
# 查看所有容器日志
# 旧版本
 docker-compose logs
# 新版本
 docker compose logs

# 查看特定容器日志
# 旧版本
 docker-compose logs -f backend
# 新版本
 docker compose logs -f backend
```

### 2. 查看应用日志

```bash
# 查看后端应用日志
# 旧版本
 docker-compose exec backend cat /logs/application.log
# 新版本
 docker compose exec backend cat /logs/application.log
```

## 常见问题与解决方案

### 1. Docker权限问题

```bash
# 将当前用户添加到docker组
sudo usermod -aG docker $USER
# 重新登录以生效
```

### 2. 端口占用问题

```bash
# 检查端口占用
netstat -tuln | grep 80
# 或
lsof -i :80
# 停止占用端口的进程
kill -9 <进程ID>
```

### 3. 数据库连接失败

- 检查`docker-compose.yml`中的数据库配置
- 确保MySQL容器正常运行
- 查看后端容器日志获取详细错误信息

### 4. 前端无法访问后端API

- 检查Nginx配置中的代理设置
- 确保前端和后端在同一Docker网络中
- 查看Nginx容器日志

## 安全建议

1. **修改默认密码**：生产环境中务必修改所有默认密码
2. **配置HTTPS**：使用SSL证书加密HTTP流量
3. **限制端口访问**：仅开放必要的端口
4. **定期备份数据**：定期备份MySQL数据库
5. **更新软件版本**：定期更新Docker和系统软件

## 后续维护

### 1. 更新应用

```bash
# 停止并删除容器
# 旧版本
 docker-compose down
# 新版本
 docker compose down

# 更新代码
git pull

# 重新构建并启动
# 旧版本
 docker-compose up -d --build
# 新版本
 docker compose up -d --build
```

### 2. 数据库备份

```bash
# 备份MySQL数据库
# 旧版本
 docker-compose exec db mysqldump -u demo_user -p demo_db > backup.sql
# 新版本
 docker compose exec db mysqldump -u demo_user -p demo_db > backup.sql
```

### 3. 数据库恢复

```bash
# 恢复MySQL数据库
# 旧版本
 docker-compose exec -i db mysql -u demo_user -p demo_db < backup.sql
# 新版本
 docker compose exec -i db mysql -u demo_user -p demo_db < backup.sql
```

## 联系方式

如有任何问题，请联系：
- 技术支持：your-email@example.com
- 腾讯云帮助文档：https://cloud.tencent.com/document/product/213


