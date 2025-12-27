# Git安装脚本 - 安装到D盘
$ErrorActionPreference = "Stop"
Write-Output "=== 开始安装Git ==="

# 创建临时目录
$tempDir = "$env:TEMP\GitInstall"
if (-not (Test-Path $tempDir)) {
    New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
    Write-Output "创建临时目录：$tempDir"
}

# 下载Git安装包
$gitInstallerUrl = "https://github.com/git-for-windows/git/releases/download/v2.45.1.windows.1/Git-2.45.1-64-bit.exe"
$gitInstallerPath = "$tempDir\Git-2.45.1-64-bit.exe"
Write-Output "下载Git安装包到：$gitInstallerPath"

# 设置SSL验证
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.SecurityProtocolType]::Tls12
[System.Net.ServicePointManager]::ServerCertificateValidationCallback = {$true}

# 下载安装包
Write-Output "开始下载..."
$webClient = New-Object System.Net.WebClient
$webClient.DownloadFile($gitInstallerUrl, $gitInstallerPath)
Write-Output "下载成功！"

# 检查文件大小
$fileSize = (Get-Item $gitInstallerPath).Length
Write-Output "安装包大小：$fileSize 字节"

# 安装Git
$installPath = "D:\Git"
$installArgs = "/VERYSILENT /NORESTART /DIR=`"$installPath`" /COMPONENTS="icons,ext,ext\shellhere,ext\guihere,gitlfs,assoc,assoc_sh""
Write-Output "安装目录：$installPath"
Write-Output "安装参数：$installArgs"

# 执行安装
Write-Output "开始安装..."
$process = Start-Process -FilePath $gitInstallerPath -ArgumentList $installArgs -Wait -PassThru
Write-Output "安装完成！退出码：$($process.ExitCode)"

# 验证安装
Write-Output "=== 验证安装 ==="
if (Test-Path $installPath) {
    Write-Output "✅ 安装目录存在：$installPath"
    
    # 列出安装目录内容
    $files = Get-ChildItem -Path $installPath -Name
    if ($files.Count -gt 0) {
        Write-Output "✅ 安装目录内容："
        $files | ForEach-Object { Write-Output "   - $_" }
        
        # 检查git.exe
        $gitExePath = "$installPath\bin\git.exe"
        if (Test-Path $gitExePath) {
            Write-Output "✅ git.exe存在：$gitExePath"
            
            # 检查Git版本
            try {
                $gitVersion = & $gitExePath --version
                Write-Output "✅ Git版本：$gitVersion"
            } catch {
                Write-Output "❌ 无法获取Git版本：$_"
            }
        } else {
            Write-Output "❌ git.exe不存在！"
            if (Test-Path "$installPath\bin") {
                Write-Output "bin目录内容："
                Get-ChildItem -Path "$installPath\bin" -Name | ForEach-Object { Write-Output "   - $_" }
            } else {
                Write-Output "bin目录不存在！"
            }
        }
    } else {
        Write-Output "❌ 安装目录为空！"
    }
} else {
    Write-Output "❌ 安装目录不存在！"
}

Write-Output "=== 安装脚本执行完成 ==="