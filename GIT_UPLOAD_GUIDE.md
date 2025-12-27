# Git安装与代码上传指南

## 一、Git安装（Windows系统）

### 1. 下载Git安装包
- 官方下载地址：[https://git-scm.com/download/win](https://git-scm.com/download/win)
- 国内镜像（推荐）：[https://npm.taobao.org/mirrors/git-for-windows/](https://npm.taobao.org/mirrors/git-for-windows/)

### 2. 安装Git
1. 双击下载的安装包开始安装
2. 选择安装路径（建议使用默认路径）
3. 选择安装组件：
   - 勾选"Git Bash Here"
   - 勾选"Git GUI Here"
   - 其他选项保持默认
4. 选择默认编辑器（建议选择熟悉的编辑器，如VS Code）
5. 配置PATH环境：选择"Use Git from Git Bash only"或"Use Git and optional Unix tools from the Command Prompt"
6. 配置行结束符：选择"Checkout Windows-style, commit Unix-style line endings"
7. 选择终端模拟器：选择"Use MinTTY (the default terminal of MSYS2)"
8. 完成安装

### 3. 验证Git安装
- 打开"Git Bash"（桌面或开始菜单中查找）
- 输入命令：`git --version`
- 若显示Git版本信息，则安装成功

## 二、代码上传到GitHub

### 1. 配置Git用户信息
打开Git Bash，输入以下命令（使用您提供的信息）：
```bash
git config --global user.name "wujinhui"
git config --global user.email "1798637834@qq.com"
```

### 2. 初始化Git仓库
在Git Bash中，导航到项目目录：
```bash
cd /e/DemoProject
```

初始化Git仓库：
```bash
git init
```

### 3. 添加所有文件到暂存区
```bash
git add .
```

### 4. 提交代码
```bash
git commit -m "Initial commit: Add complete demo project"
```

### 5. 添加远程仓库
使用您提供的GitHub仓库地址：
```bash
git remote add origin https://github.com/wujinhui/demo-project.git
```

### 6. 推送代码到GitHub
```bash
git push -u origin main
```

**注意**：
- 首次推送时，Git会要求您输入GitHub的用户名和密码（或个人访问令牌）
- 如果遇到"fatal: The current branch main has no upstream branch"错误，可以尝试：
  ```bash
  git push --set-upstream origin main
  ```

## 三、常见问题解决

### 1. 用户名或密码错误
- 确保输入的GitHub用户名和密码（或个人访问令牌）正确
- 如果使用GitHub个人访问令牌，请确保令牌具有"repo"权限

### 2. 网络连接问题
- 检查网络连接
- 如果在国内访问GitHub较慢，可以考虑使用代理

### 3. 分支名称问题
- 如果GitHub仓库默认分支是"master"而非"main"，请使用：
  ```bash
  git push -u origin master
  ```

## 四、后续操作

代码上传完成后，您可以：
- 在GitHub仓库中查看上传的代码
- 邀请团队成员协作
- 设置仓库的可见性（公开/私有）
- 配置GitHub Actions自动构建和部署

如有其他问题，请随时联系技术支持！
