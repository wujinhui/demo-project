# 终端输出限制解决方案示例
# 由于Trae AI IDE的终端输出限制，我们可以将命令结果输出到文件中查看

# 示例1：检查Git安装情况
Write-Host "正在检查Git安装情况..."
$gitPath = "D:\Git"
if (Test-Path $gitPath) {
    "✅ Git目录存在：$gitPath" | Out-File -FilePath git_status.txt
    "
目录内容：" | Out-File -FilePath git_status.txt -Append
    Get-ChildItem -Path $gitPath | Format-Table -AutoSize | Out-File -FilePath git_status.txt -Append
    
    $gitExePath = "$gitPath\bin\git.exe"
    if (Test-Path $gitExePath) {
        "
✅ git.exe存在：$gitExePath" | Out-File -FilePath git_status.txt -Append
        "
Git版本信息：" | Out-File -FilePath git_status.txt -Append
        & $gitExePath --version | Out-File -FilePath git_status.txt -Append
    } else {
        "
❌ git.exe不存在！" | Out-File -FilePath git_status.txt -Append
    }
} else {
    "❌ Git目录不存在！" | Out-File -FilePath git_status.txt -Append
}

# 示例2：查看当前目录结构
Write-Host "正在查看当前目录结构..."
"当前目录结构：" | Out-File -FilePath directory_list.txt
Get-ChildItem -Path "." -Recurse -Depth 2 | Format-Table -AutoSize | Out-File -FilePath directory_list.txt -Append

Write-Host "
命令执行完成！结果已保存到文件："
Write-Host "1. git_status.txt - Git安装情况"
Write-Host "2. directory_list.txt - 当前目录结构"
Write-Host "
使用view_files工具查看文件内容，例如："
Write-Host "view_files --files [{\"file_path\": \"git_status.txt\", \"read_entire_file\": true}]
