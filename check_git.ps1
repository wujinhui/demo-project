# 简单验证脚本
if (Test-Path "D:\Git") {
    "Git安装目录存在：D:\Git" | Out-File -FilePath ".\check_git.txt" -Encoding UTF8
    "目录内容：" | Out-File -FilePath ".\check_git.txt" -Append -Encoding UTF8
    Get-ChildItem -Path "D:\Git" -Name | Out-File -FilePath ".\check_git.txt" -Append -Encoding UTF8
} else {
    "Git安装目录不存在！" | Out-File -FilePath ".\check_git.txt" -Encoding UTF8
}
"检查完成！" | Out-File -FilePath ".\check_git.txt" -Append -Encoding UTF8