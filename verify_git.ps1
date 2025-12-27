# 验证Git安装脚本
$ErrorActionPreference = "Continue"

# 创建结果文件
$resultFile = "$PSScriptRoot\git_install_result.txt"
Set-Content -Path $resultFile -Value "=== Git安装验证结果 ===`n" -Encoding UTF8

# 检查Git安装目录
Add-Content -Path $resultFile -Value "1. 检查Git安装目录：D:\Git`n" -Encoding UTF8
if (Test-Path "D:\Git") {
    Add-Content -Path $resultFile -Value "✅ 安装目录存在！`n" -Encoding UTF8
    
    # 列出安装目录内容
    $files = Get-ChildItem -Path "D:\Git" -Name
    if ($files.Count -gt 0) {
        Add-Content -Path $resultFile -Value "   目录内容：`n" -Encoding UTF8
        foreach ($file in $files) {
            Add-Content -Path $resultFile -Value "   - $file`n" -Encoding UTF8
        }
    } else {
        Add-Content -Path $resultFile -Value "❌ 安装目录为空！`n" -Encoding UTF8
    }
    
    # 检查git.exe
    $gitExePath = "D:\Git\bin\git.exe"
    Add-Content -Path $resultFile -Value "`n2. 检查git.exe：$gitExePath`n" -Encoding UTF8
    if (Test-Path $gitExePath) {
        Add-Content -Path $resultFile -Value "✅ git.exe存在！`n" -Encoding UTF8
        
        # 检查Git版本
        try {
            $gitVersion = & $gitExePath --version
            Add-Content -Path $resultFile -Value "   Git版本：$gitVersion`n" -Encoding UTF8
        } catch {
            Add-Content -Path $resultFile -Value "   ❌ 无法获取Git版本：$_`n" -Encoding UTF8
        }
    } else {
        Add-Content -Path $resultFile -Value "❌ git.exe不存在！`n" -Encoding UTF8
    }
} else {
    Add-Content -Path $resultFile -Value "❌ 安装目录不存在！`n" -Encoding UTF8
}

# 检查临时目录中的安装包
Add-Content -Path $resultFile -Value "`n3. 检查临时安装包`n" -Encoding UTF8
$tempDir = "$env:TEMP\GitInstall"
if (Test-Path $tempDir) {
    Add-Content -Path $resultFile -Value "   临时目录存在：$tempDir`n" -Encoding UTF8
    $gitInstallerPath = "$tempDir\Git-2.45.1-64-bit.exe"
    if (Test-Path $gitInstallerPath) {
        $fileSize = (Get-Item $gitInstallerPath).Length / 1MB
        Add-Content -Path $resultFile -Value "   ✅ 安装包存在！大小：$fileSize.ToString('0.00') MB`n" -Encoding UTF8
    } else {
        Add-Content -Path $resultFile -Value "   ❌ 安装包不存在！`n" -Encoding UTF8
    }
} else {
    Add-Content -Path $resultFile -Value "   ❌ 临时目录不存在！`n" -Encoding UTF8
}

Add-Content -Path $resultFile -Value "`n=== 验证完成 ===`n" -Encoding UTF8
Write-Output "验证完成！结果已写入：$resultFile"

# 读取并显示结果
Write-Output "`n" + (Get-Content -Path $resultFile -Raw)