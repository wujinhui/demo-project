@echo off
if exist "D:\Git" (
    echo Git安装目录存在
    dir "D:\Git" > git_check.txt 2>&1
) else (
    echo Git安装目录不存在 > git_check.txt
)
echo 检查完成！ >> git_check.txt