# GitHub连接超时问题修复脚本
$ErrorActionPreference = "Continue"

Write-Output "======================================="
Write-Output "GitHub连接超时修复工具"
Write-Output "======================================="
Write-Output "诊断到的问题：Connection timed out to github.com:443"
Write-Output "提供以下修复选项：`n"

Write-Output "1. 检查并修复Git安装"
Write-Output "2. 移除可能的代理设置干扰"
Write-Output "3. 增加Git网络超时时间"
Write-Output "4. 配置使用SSH替代HTTPS"
Write-Output "5. 使用GitHub镜像加速服务"
Write-Output "6. 修复所有问题（推荐）`n"

$choice = Read-Host -Prompt "请输入要执行的选项编号 (1-6)"
Write-Output "`n开始执行修复...`n"

# 结果文件
$resultFile = "$PSScriptRoot\github_fix_result.txt"
Set-Content -Path $resultFile -Value "=== GitHub连接问题修复结果 ===`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "修复时间：$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n`n" -Encoding UTF8

# Git路径配置
$gitPaths = @(
    "D:\Git\bin\git.exe",
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files (x86)\Git\bin\git.exe",
    "$env:USERPROFILE\AppData\Local\Programs\Git\bin\git.exe"
)

function Find-GitExecutable {
    foreach ($path in $gitPaths) {
        if (Test-Path $path) {
            return $path
        }
    }
    return $null
}

$gitExe = Find-GitExecutable

# 修复选项1：检查并修复Git安装
if ($choice -eq "1" -or $choice -eq "6") {
    Add-Content -Path $resultFile -Value "1. 检查Git安装`n" -Encoding UTF8
    
    if ($gitExe) {
        Add-Content -Path $resultFile -Value "   ✅ Git已安装：$gitExe`n" -Encoding UTF8
        try {
            $gitVersion = & "$gitExe" --version 2>&1
            Add-Content -Path $resultFile -Value "   Git版本：$gitVersion`n" -Encoding UTF8
        } catch {
            Add-Content -Path $resultFile -Value "   ❌ 获取Git版本失败：$($_.Exception.Message)`n" -Encoding UTF8
        }
    } else {
        Add-Content -Path $resultFile -Value "   ❌ Git未找到！`n" -Encoding UTF8
        Add-Content -Path $resultFile -Value "   建议：重新安装Git并确保添加到系统PATH`n" -Encoding UTF8
        Write-Output "⚠️ Git未找到，请重新安装Git！"
    }
    Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
}

# 修复选项2：移除可能的代理设置干扰
if ($choice -eq "2" -or $choice -eq "6") {
    Add-Content -Path $resultFile -Value "2. 处理代理设置`n" -Encoding UTF8
    
    # 检查并移除系统代理环境变量
    $proxyVars = @('HTTP_PROXY', 'HTTPS_PROXY', 'http_proxy', 'https_proxy')
    foreach ($var in $proxyVars) {
        if (Test-Path "Env:$var") {
            $value = (Get-Item "Env:$var").Value
            Add-Content -Path $resultFile -Value "   移除系统代理变量 $var：$value`n" -Encoding UTF8
            Remove-Item "Env:$var" -Force
        }
    }
    
    # 检查并移除Git代理设置
    if ($gitExe) {
        try {
            # 检查当前代理设置
            $currentHttpProxy = & "$gitExe" config --global http.proxy 2>&1
            $currentHttpsProxy = & "$gitExe" config --global https.proxy 2>&1
            
            if ($currentHttpProxy -and $currentHttpProxy -notmatch "fatal:") {
                Add-Content -Path $resultFile -Value "   移除Git HTTP代理：$currentHttpProxy`n" -Encoding UTF8
                & "$gitExe" config --global --unset http.proxy 2>&1 | Out-Null
            }
            
            if ($currentHttpsProxy -and $currentHttpsProxy -notmatch "fatal:") {
                Add-Content -Path $resultFile -Value "   移除Git HTTPS代理：$currentHttpsProxy`n" -Encoding UTF8
                & "$gitExe" config --global --unset https.proxy 2>&1 | Out-Null
            }
            
            if (-not $currentHttpProxy -or $currentHttpProxy -match "fatal:") {
                Add-Content -Path $resultFile -Value "   Git HTTP代理：未设置`n" -Encoding UTF8
            }
            
            if (-not $currentHttpsProxy -or $currentHttpsProxy -match "fatal:") {
                Add-Content -Path $resultFile -Value "   Git HTTPS代理：未设置`n" -Encoding UTF8
            }
            
        } catch {
            Add-Content -Path $resultFile -Value "   ❌ 处理Git代理设置失败：$($_.Exception.Message)`n" -Encoding UTF8
        }
    }
    
    Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
    Write-Output "✅ 代理设置处理完成！"
}

# 修复选项3：增加Git网络超时时间
if ($choice -eq "3" -or $choice -eq "6") {
    Add-Content -Path $resultFile -Value "3. 增加Git网络超时时间`n" -Encoding UTF8
    
    if ($gitExe) {
        try {
            # 设置Git网络超时参数
            & "$gitExe" config --global http.lowSpeedLimit 1000 2>&1 | Out-Null
            & "$gitExe" config --global http.lowSpeedTime 600 2>&1 | Out-Null
            & "$gitExe" config --global http.timeout 300 2>&1 | Out-Null
            
            Add-Content -Path $resultFile -Value "   ✅ 设置Git HTTP低速限制：1000 bytes/s`n" -Encoding UTF8
            Add-Content -Path $resultFile -Value "   ✅ 设置Git HTTP低速超时：600 seconds`n" -Encoding UTF8
            Add-Content -Path $resultFile -Value "   ✅ 设置Git HTTP整体超时：300 seconds`n" -Encoding UTF8
            
        } catch {
            Add-Content -Path $resultFile -Value "   ❌ 设置Git超时失败：$($_.Exception.Message)`n" -Encoding UTF8
        }
    } else {
        Add-Content -Path $resultFile -Value "   ❌ Git未找到，无法设置超时`n" -Encoding UTF8
    }
    
    Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
    Write-Output "✅ Git超时时间设置完成！"
}

# 修复选项4：配置使用SSH替代HTTPS
if ($choice -eq "4" -or $choice -eq "6") {
    Add-Content -Path $resultFile -Value "4. 配置使用SSH替代HTTPS`n" -Encoding UTF8
    
    if ($gitExe) {
        try {
            # 检查当前仓库的远程地址
            if (Test-Path ".git") {
                $currentRemote = & "$gitExe" remote -v 2>&1
                if ($currentRemote -match "https://github.com/") {
                    Add-Content -Path $resultFile -Value "   当前远程地址（HTTPS）：$($currentRemote[0])`n" -Encoding UTF8
                    
                    # 提取用户名和仓库名
                    if ($currentRemote -match "https://github.com/([^/]+)/([^.]+).git") {
                        $username = $matches[1]
                        $repo = $matches[2]
                        $sshUrl = "git@github.com:$username/$repo.git"
                        
                        Add-Content -Path $resultFile -Value "   建议SSH地址：$sshUrl`n" -Encoding UTF8
                        Add-Content -Path $resultFile -Value "   请手动执行：git remote set-url origin $sshUrl`n" -Encoding UTF8
                        Write-Output "⚠️ 请手动执行以下命令切换到SSH："
                        Write-Output "   git remote set-url origin $sshUrl"
                    }
                } else {
                    Add-Content -Path $resultFile -Value "   当前已使用SSH或其他协议`n" -Encoding UTF8
                }
            } else {
                Add-Content -Path $resultFile -Value "   当前目录不是Git仓库`n" -Encoding UTF8
            }
            
        } catch {
            Add-Content -Path $resultFile -Value "   ❌ 检查远程仓库失败：$($_.Exception.Message)`n" -Encoding UTF8
        }
    } else {
        Add-Content -Path $resultFile -Value "   ❌ Git未找到`n" -Encoding UTF8
    }
    
    Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
    Write-Output "✅ SSH配置建议已生成！"
}

# 修复选项5：使用GitHub镜像加速服务
if ($choice -eq "5" -or $choice -eq "6") {
    Add-Content -Path $resultFile -Value "5. 配置GitHub镜像加速`n" -Encoding UTF8
    
    if ($gitExe) {
        try {
            # 检查当前仓库的远程地址
            if (Test-Path ".git") {
                $currentRemote = & "$gitExe" remote -v 2>&1
                if ($currentRemote -match "https://github.com/") {
                    Add-Content -Path $resultFile -Value "   当前远程地址：$($currentRemote[0])`n" -Encoding UTF8
                    
                    # 提供GitHub镜像选项
                    Add-Content -Path $resultFile -Value "   可用的GitHub镜像服务：`n" -Encoding UTF8
                    Add-Content -Path $resultFile -Value "   1. https://github.com.cnpmjs.org/`n" -Encoding UTF8
                    Add-Content -Path $resultFile -Value "   2. https://hub.fastgit.org/`n" -Encoding UTF8
                    
                    # 示例：替换为cnpmjs镜像
                    if ($currentRemote -match "https://github.com/([^/]+)/([^.]+).git") {
                        $username = $matches[1]
                        $repo = $matches[2]
                        $mirrorUrl = "https://github.com.cnpmjs.org/$username/$repo.git"
                        
                        Add-Content -Path $resultFile -Value "   示例：使用cnpmjs镜像`n" -Encoding UTF8
                        Add-Content -Path $resultFile -Value "   git remote set-url origin $mirrorUrl`n" -Encoding UTF8
                        Write-Output "⚠️ 请手动执行以下命令使用GitHub镜像："
                        Write-Output "   git remote set-url origin $mirrorUrl"
                    }
                }
            } else {
                Add-Content -Path $resultFile -Value "   当前目录不是Git仓库`n" -Encoding UTF8
            }
            
        } catch {
            Add-Content -Path $resultFile -Value "   ❌ 检查远程仓库失败：$($_.Exception.Message)`n" -Encoding UTF8
        }
    } else {
        Add-Content -Path $resultFile -Value "   ❌ Git未找到`n" -Encoding UTF8
    }
    
    Add-Content -Path $resultFile -Value "`n" -Encoding UTF8
    Write-Output "✅ GitHub镜像配置建议已生成！"
}

# 添加额外的网络检查
Add-Content -Path $resultFile -Value "6. 网络连接额外检查`n" -Encoding UTF8

# 测试到GitHub的ping连接
try {
    $pingResult = Test-Connection -ComputerName github.com -Count 3 -Quiet -ErrorAction SilentlyContinue
    if ($pingResult) {
        Add-Content -Path $resultFile -Value "   ✅ Ping测试成功（GitHub可访问）`n" -Encoding UTF8
    } else {
        Add-Content -Path $resultFile -Value "   ❌ Ping测试失败（网络可能有限制）`n" -Encoding UTF8
    }
} catch {
    Add-Content -Path $resultFile -Value "   ❌ Ping测试异常：$($_.Exception.Message)`n" -Encoding UTF8
}

# 测试到8.8.8.8的连接（检查网络连通性）
try {
    $dnsPing = Test-Connection -ComputerName 8.8.8.8 -Count 2 -Quiet -ErrorAction SilentlyContinue
    if ($dnsPing) {
        Add-Content -Path $resultFile -Value "   ✅ 网络连通性测试正常`n" -Encoding UTF8
    } else {
        Add-Content -Path $resultFile -Value "   ❌ 网络连通性测试失败`n" -Encoding UTF8
    }
} catch {
    Add-Content -Path $resultFile -Value "   ❌ 网络连通性测试异常`n" -Encoding UTF8
}

Add-Content -Path $resultFile -Value "`n=== 修复完成 ===`n" -Encoding UTF8

Write-Output "`n======================================="
Write-Output "修复完成！"
Write-Output "======================================="
Write-Output "修复结果已保存到：$resultFile"
Write-Output "`n建议执行以下命令测试连接："
Write-Output "git ls-remote origin"
Write-Output "git fetch origin`n"

if ($choice -eq "6") {
    Write-Output "已执行完整修复，主要包括："
    Write-Output "1. 检查Git安装状态"
    Write-Output "2. 移除可能的代理干扰"
    Write-Output "3. 增加Git网络超时时间"
    Write-Output "4. 提供SSH切换建议"
    Write-Output "5. 提供GitHub镜像选项`n"
}

Write-Output "如果问题仍然存在，请："
Write-Output "- 检查服务器防火墙设置"
Write-Output "- 确认网络没有访问限制"
Write-Output "- 尝试使用VPN或代理服务"
Write-Output "- 联系服务器管理员`n"
