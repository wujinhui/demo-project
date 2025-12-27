# GitHub连接超时问题修复脚本 - 简化版
$ErrorActionPreference = "Continue"

Write-Output "======================================="
Write-Output "GitHub连接超时修复工具 (简化版)"
Write-Output "======================================="
Write-Output "诊断到的问题：Connection timed out to github.com:443"
Write-Output "正在执行自动修复...`n"

# 结果文件
$resultFile = "$PSScriptRoot\github_fix_result.txt"
Set-Content -Path $resultFile -Value "=== GitHub连接问题修复结果 ===`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "修复时间：$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n`n" -Encoding UTF8

# 1. 检查Git安装
Add-Content -Path $resultFile -Value "1. 检查Git安装`n" -Encoding UTF8

$gitPaths = @(
    "D:\Git\bin\git.exe",
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files (x86)\Git\bin\git.exe",
    "$env:USERPROFILE\AppData\Local\Programs\Git\bin\git.exe"
)

$gitExe = $null
foreach ($path in $gitPaths) {
    if (Test-Path $path) {
        $gitExe = $path
        break
    }
}

if ($gitExe) {
    Add-Content -Path $resultFile -Value "   ✅ Git已安装：$gitExe`n" -Encoding UTF8
    try {
        $gitVersion = & "$gitExe" --version 2>&1
        Add-Content -Path $resultFile -Value "   Git版本：$gitVersion`n" -Encoding UTF8
    } catch {
        Add-Content -Path $resultFile -Value "   ❌ 获取Git版本失败：$($_.Exception.Message)`n" -Encoding UTF8
    }
} else {
    Add-Content -Path $resultFile -Value "   ❌ Git未找到！请重新安装Git。`n" -Encoding UTF8
    Write-Output "❌ Git未找到！请重新安装Git。"
}

Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 2. 移除代理设置干扰
Add-Content -Path $resultFile -Value "2. 移除代理设置干扰`n" -Encoding UTF8

# 移除系统代理环境变量
$proxyVars = @('HTTP_PROXY', 'HTTPS_PROXY', 'http_proxy', 'https_proxy')
foreach ($var in $proxyVars) {
    if (Test-Path "Env:$var") {
        $value = (Get-Item "Env:$var").Value
        Add-Content -Path $resultFile -Value "   移除系统代理变量 $var：$value`n" -Encoding UTF8
        Remove-Item "Env:$var" -Force
    }
}

# 移除Git代理设置
if ($gitExe) {
    try {
        & "$gitExe" config --global --unset http.proxy 2>&1 | Out-Null
        & "$gitExe" config --global --unset https.proxy 2>&1 | Out-Null
        Add-Content -Path $resultFile -Value "   ✅ 已移除Git全局代理设置`n" -Encoding UTF8
    } catch {
        Add-Content -Path $resultFile -Value "   ❌ 移除Git代理设置失败：$($_.Exception.Message)`n" -Encoding UTF8
    }
}

Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
Write-Output "✅ 代理设置已清理！"

# 3. 增加Git网络超时时间
Add-Content -Path $resultFile -Value "3. 增加Git网络超时时间`n" -Encoding UTF8

if ($gitExe) {
    try {
        & "$gitExe" config --global http.lowSpeedLimit 1000 2>&1 | Out-Null
        & "$gitExe" config --global http.lowSpeedTime 600 2>&1 | Out-Null
        & "$gitExe" config --global http.timeout 300 2>&1 | Out-Null
        
        Add-Content -Path $resultFile -Value "   ✅ 设置Git HTTP低速限制：1000 bytes/s`n" -Encoding UTF8
        Add-Content -Path $resultFile -Value "   ✅ 设置Git HTTP低速超时：600 seconds`n" -Encoding UTF8
        Add-Content -Path $resultFile -Value "   ✅ 设置Git HTTP整体超时：300 seconds`n" -Encoding UTF8
        
    } catch {
        Add-Content -Path $resultFile -Value "   ❌ 设置Git超时失败：$($_.Exception.Message)`n" -Encoding UTF8
    }
}

Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
Write-Output "✅ Git超时时间已调整！"

# 4. 显示SSH配置建议
Add-Content -Path $resultFile -Value "4. SSH配置建议`n" -Encoding UTF8

if ($gitExe -and (Test-Path ".git")) {
    try {
        $remoteInfo = & "$gitExe" remote -v
        if ($remoteInfo -like "*https://github.com/*") {
            Add-Content -Path $resultFile -Value "   当前使用HTTPS协议连接GitHub`n" -Encoding UTF8
            Add-Content -Path $resultFile -Value "   建议使用SSH协议以提高稳定性：`n" -Encoding UTF8
            Add-Content -Path $resultFile -Value "   1. 生成SSH密钥：ssh-keygen -t ed25519 -C ""your_email@example.com""`n" -Encoding UTF8
            Add-Content -Path $resultFile -Value "   2. 添加公钥到GitHub账户`n" -Encoding UTF8
            Add-Content -Path $resultFile -Value "   3. 更换远程地址：git remote set-url origin git@github.com:username/repo.git`n" -Encoding UTF8
        }
    } catch {
        Add-Content -Path $resultFile -Value "   ❌ 检查远程仓库失败：$($_.Exception.Message)`n" -Encoding UTF8
    }
}

Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 5. 显示GitHub镜像建议
Add-Content -Path $resultFile -Value "5. GitHub镜像建议`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   如果网络限制严重，可尝试使用GitHub镜像：`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   - cnpmjs镜像：https://github.com.cnpmjs.org/username/repo.git`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   - fastgit镜像：https://hub.fastgit.org/username/repo.git`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   更换命令：git remote set-url origin 镜像地址`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 6. 网络连接检查
Add-Content -Path $resultFile -Value "6. 网络连接检查`n" -Encoding UTF8

# 测试DNS解析
try {
    $dnsResult = Resolve-DnsName -Name github.com -Type A -ErrorAction Stop
    Add-Content -Path $resultFile -Value "   ✅ DNS解析成功`n" -Encoding UTF8
    Add-Content -Path $resultFile -Value "   GitHub IP: $($dnsResult.IPAddress[0])`n" -Encoding UTF8
} catch {
    Add-Content -Path $resultFile -Value "   ❌ DNS解析失败：$($_.Exception.Message)`n" -Encoding UTF8
}

# 测试网络连通性
try {
    $pingResult = Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet -ErrorAction SilentlyContinue
    if ($pingResult) {
        Add-Content -Path $resultFile -Value "   ✅ 网络连通性正常`n" -Encoding UTF8
    } else {
        Add-Content -Path $resultFile -Value "   ❌ 网络连通性异常`n" -Encoding UTF8
    }
} catch {
    Add-Content -Path $resultFile -Value "   ❌ 网络测试失败`n" -Encoding UTF8
}

Add-Content -Path $resultFile -Value "`n=== 修复完成 ===`n" -Encoding UTF8

Write-Output "`n======================================="
Write-Output "修复完成！"
Write-Output "======================================="
Write-Output "修复结果已保存到：$resultFile"
Write-Output "`n建议执行以下命令测试连接："
Write-Output "git ls-remote origin"
Write-Output "git fetch origin`n"

Write-Output "常见问题解决方案："
Write-Output "1. 检查服务器防火墙是否允许GitHub访问"
Write-Output "2. 确认网络没有流量限制"
Write-Output "3. 尝试使用VPN或代理服务"
Write-Output "4. 联系服务器管理员`n"
