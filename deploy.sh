#!/bin/bash

# 部署脚本：用于在腾讯云Linux CentOS Stream 9服务器上部署前后端分离应用

echo "========================================"
echo "前后端分离应用部署脚本"
echo "服务器：腾讯云 Linux CentOS Stream 9"
echo "========================================"

# 1. 更新系统包
echo "\n1. 更新系统包..."
sudo dnf update -y

# 2. 安装必要的依赖
echo "\n2. 安装必要的依赖..."
sudo dnf install -y git wget curl

# 3. 安装 Docker
echo "\n3. 安装 Docker..."
# 添加 Docker 仓库（使用阿里云镜像源，解决国内访问问题）
sudo dnf config-manager --add-repo=http://mirrors.aliyun.com/docker-ce/linux/centos/docker-ce.repo
# 安装 Docker
sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
# 启动 Docker 服务
sudo systemctl start docker
# 设置 Docker 开机自启
sudo systemctl enable docker
# 将当前用户添加到 docker 组
# sudo usermod -aG docker $USER

# 4. 安装 Docker Compose
echo "\n4. 安装 Docker Compose..."
# 下载 Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/download/v2.20.3/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
# 设置执行权限
sudo chmod +x /usr/local/bin/docker-compose

# 5. 获取项目代码
echo "\n5. 获取项目代码..."
echo "请选择代码获取方式："
echo "1. 从GitHub克隆代码"
echo "2. 使用已上传到服务器的本地代码"
read -p "请输入选项 (1/2): " code_option

case $code_option in
    1)
        # 从GitHub克隆代码
        read -p "请输入GitHub仓库地址: " git_repo_url
        # 提取仓库名称（从URL中获取）
        repo_name=$(basename "$git_repo_url" .git)
        echo "正在克隆仓库: $repo_name..."
        git clone "$git_repo_url"
        
        if [ $? -eq 0 ]; then
            echo "代码克隆成功！"
            project_dir="$repo_name"
        else
            echo "代码克隆失败，请检查仓库地址是否正确。"
            exit 1
        fi
        ;;
    2)
        # 使用本地代码
        read -p "请输入项目代码所在目录的绝对路径: " project_dir
        
        if [ ! -d "$project_dir" ]; then
            echo "目录不存在，请检查路径是否正确。"
            exit 1
        else
            echo "使用本地代码目录: $project_dir"
        fi
        ;;
    *)
        echo "无效选项，默认使用本地代码。"
        read -p "请输入项目代码所在目录的绝对路径: " project_dir
        
        if [ ! -d "$project_dir" ]; then
            echo "目录不存在，请检查路径是否正确。"
            exit 1
        fi
        ;;
esac

# 6. 进入项目目录
echo "\n6. 进入项目目录..."
cd "$project_dir"
current_dir=$(pwd)
echo "当前目录: $current_dir"

# 7. 检查docker-compose.yml文件是否存在
if [ ! -f "docker-compose.yml" ]; then
    echo "错误: docker-compose.yml文件不存在，请检查项目目录是否正确。"
    exit 1
fi

# 8. 构建并启动 Docker 容器
echo "\n7. 构建并启动 Docker 容器..."
echo "执行命令: docker-compose up -d"
# 尝试使用旧版本docker-compose命令
docker-compose up -d

if [ $? -ne 0 ]; then
    echo "旧版本docker-compose命令执行失败，尝试使用新版本docker compose命令..."
    docker compose up -d
    
    if [ $? -ne 0 ]; then
        echo "Docker容器启动失败，请检查日志并解决问题。"
        exit 1
    fi
fi

# 9. 查看容器状态
echo "\n8. 查看容器状态..."
echo "执行命令: docker-compose ps"
docker-compose ps

if [ $? -ne 0 ]; then
    echo "执行新版本命令: docker compose ps"
    docker compose ps
fi

echo "\n========================================"
echo "部署脚本执行完成！"
echo "========================================"
echo "后续操作建议："
echo "1. 检查容器运行状态: docker-compose ps 或 docker compose ps"
echo "2. 查看应用日志: docker-compose logs -f 或 docker compose logs -f"
echo "3. 前端访问地址: http://服务器IP地址"
echo "4. 后端API地址: http://服务器IP地址:8080"
echo "========================================"