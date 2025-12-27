# 网络连接诊断脚本 - 针对GitHub连接问题
$ErrorActionPreference = "Continue"

# 创建结果文件
$resultFile = "$PSScriptRoot\network_diagnosis.txt"
Set-Content -Path $resultFile -Value "=== GitHub网络连接诊断结果 ===`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "诊断时间：$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')`n`n" -Encoding UTF8

# 1. 基本系统信息
Add-Content -Path $resultFile -Value "1. 系统信息`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   操作系统：$($env:OS)`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   计算机名：$($env:COMPUTERNAME)`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   PowerShell版本：$($PSVersionTable.PSVersion)`n`n" -Encoding UTF8

# 2. DNS解析测试
Add-Content -Path $resultFile -Value "2. DNS解析测试`n" -Encoding UTF8
try {
    $dnsResult = Resolve-DnsName -Name github.com -Type A -ErrorAction Stop
    Add-Content -Path $resultFile -Value "   ✅ DNS解析成功！`n" -Encoding UTF8
    Add-Content -Path $resultFile -Value "   GitHub IP地址：`n" -Encoding UTF8
    foreach ($ip in $dnsResult.IPAddress) {
        Add-Content -Path $resultFile -Value "   - $ip`n" -Encoding UTF8
    }
} catch {
    Add-Content -Path $resultFile -Value "   ❌ DNS解析失败：$($_.Exception.Message)`n" -Encoding UTF8
}
Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 3. TCP端口443连接测试
Add-Content -Path $resultFile -Value "3. TCP端口443连接测试`n" -Encoding UTF8
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $tcpClient.ConnectTimeout = 10000  # 10秒超时
    $tcpClient.Connect("github.com", 443)
    Add-Content -Path $resultFile -Value "   ✅ TCP连接成功！可以连接到github.com:443`n" -Encoding UTF8
    $tcpClient.Close()
} catch {
    Add-Content -Path $resultFile -Value "   ❌ TCP连接失败：$($_.Exception.Message)`n" -Encoding UTF8
}
Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 4. HTTPS请求测试
Add-Content -Path $resultFile -Value "4. HTTPS请求测试`n" -Encoding UTF8
try {
    $httpClient = New-Object System.Net.Http.HttpClient
    $httpClient.Timeout = [TimeSpan]::FromSeconds(10)
    $response = $httpClient.GetAsync("https://github.com").Result
    Add-Content -Path $resultFile -Value "   ✅ HTTPS请求成功！`n" -Encoding UTF8
    Add-Content -Path $resultFile -Value "   响应状态：$($response.StatusCode)`n" -Encoding UTF8
} catch {
    Add-Content -Path $resultFile -Value "   ❌ HTTPS请求失败：$($_.Exception.Message)`n" -Encoding UTF8
}
Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 5. 系统代理设置检查
Add-Content -Path $resultFile -Value "5. 系统代理设置`n" -Encoding UTF8
# 检查IE代理设置
$proxySettings = Get-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Internet Settings" -Name ProxyEnable, ProxyServer, ProxyOverride -ErrorAction SilentlyContinue
if ($proxySettings) {
    Add-Content -Path $resultFile -Value "   IE代理已启用：$(if ($proxySettings.ProxyEnable -eq 1) { 'Yes' } else { 'No' })`n" -Encoding UTF8
    if ($proxySettings.ProxyServer) {
        Add-Content -Path $resultFile -Value "   IE代理服务器：$($proxySettings.ProxyServer)`n" -Encoding UTF8
    }
    if ($proxySettings.ProxyOverride) {
        Add-Content -Path $resultFile -Value "   IE代理例外：$($proxySettings.ProxyOverride)`n" -Encoding UTF8
    }
} else {
    Add-Content -Path $resultFile -Value "   无法读取IE代理设置`n" -Encoding UTF8
}

# 检查环境变量中的代理设置
$envVars = @('HTTP_PROXY', 'HTTPS_PROXY', 'NO_PROXY')
foreach ($var in $envVars) {
    if (Test-Path "Env:$var") {
        Add-Content -Path $resultFile -Value "   $var：$(Get-Item "Env:$var").Value`n" -Encoding UTF8
    }
}
Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 6. Git网络配置检查
Add-Content -Path $resultFile -Value "6. Git网络配置`n" -Encoding UTF8

# 检查Git是否可用
$gitPath = "D:\Git\bin\git.exe"
if (Test-Path $gitPath) {
    # 检查Git代理设置
    try {
        $gitProxy = & "$gitPath" config --global http.proxy 2>&1
        if ($gitProxy) {
            Add-Content -Path $resultFile -Value "   Git全局HTTP代理：$gitProxy`n" -Encoding UTF8
        } else {
            Add-Content -Path $resultFile -Value "   Git全局HTTP代理：未设置`n" -Encoding UTF8
        }
        
        $gitHttpsProxy = & "$gitPath" config --global https.proxy 2>&1
        if ($gitHttpsProxy) {
            Add-Content -Path $resultFile -Value "   Git全局HTTPS代理：$gitHttpsProxy`n" -Encoding UTF8
        } else {
            Add-Content -Path $resultFile -Value "   Git全局HTTPS代理：未设置`n" -Encoding UTF8
        }
        
        # 检查Git网络超时设置
        $gitTimeout = & "$gitPath" config --global http.lowSpeedLimit 2>&1
        if ($gitTimeout) {
            Add-Content -Path $resultFile -Value "   GitHTTP低速限制：$gitTimeout`n" -Encoding UTF8
        }
        
        $gitTimeoutTime = & "$gitPath" config --global http.lowSpeedTime 2>&1
        if ($gitTimeoutTime) {
            Add-Content -Path $resultFile -Value "   GitHTTP低速超时时间：$gitTimeoutTime`n" -Encoding UTF8
        }
        
    } catch {
        Add-Content -Path $resultFile -Value "   ❌ 获取Git配置失败：$($_.Exception.Message)`n" -Encoding UTF8
    }
} else {
    Add-Content -Path $resultFile -Value "   ❌ Git未找到（D:\Git\bin\git.exe）`n" -Encoding UTF8
}
Add-Content -Path $resultFile -Value "`n" -Encoding UTF8

# 7. 可能的解决方案
Add-Content -Path $resultFile -Value "7. 可能的解决方案`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   问题：Connection timed out（连接超时）`n`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "   解决方案1：检查网络连接`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 确认服务器可以访问其他网站`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 检查防火墙设置是否阻止了GitHub连接`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 检查网络是否有流量限制`n`n" -Encoding UTF8

Add-Content -Path $resultFile -Value "   解决方案2：检查DNS设置`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 尝试使用公共DNS：8.8.8.8 或 1.1.1.1`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 刷新DNS缓存：ipconfig /flushdns`n`n" -Encoding UTF8

Add-Content -Path $resultFile -Value "   解决方案3：代理设置`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 如果需要代理，配置Git代理：`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global http.proxy http://proxy.example.com:8080`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global https.proxy https://proxy.example.com:8080`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 如果不需要代理，移除Git代理：`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global --unset http.proxy`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global --unset https.proxy`n`n" -Encoding UTF8

Add-Content -Path $resultFile -Value "   解决方案4：增加Git超时时间`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 增加HTTP超时：`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global http.lowSpeedLimit 1000`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global http.lowSpeedTime 600`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 增加整体超时：`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git config --global http.timeout 300`n`n" -Encoding UTF8

Add-Content -Path $resultFile -Value "   解决方案5：使用SSH替代HTTPS`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 生成SSH密钥并添加到GitHub`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 更改远程仓库地址为SSH格式`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "        git remote set-url origin git@github.com:username/repo.git`n`n" -Encoding UTF8

Add-Content -Path $resultFile -Value "   解决方案6：使用GitHub镜像或加速服务`n" -Encoding UTF8
Add-Content -Path $resultFile -Value "      - 尝试使用GitHub的国内镜像服务`n`n" -Encoding UTF8

Add-Content -Path $resultFile -Value "=== 诊断完成 ===`n" -Encoding UTF8
Write-Output "网络诊断完成！结果已写入：$resultFile"

# 读取并显示结果
Write-Output "`n`n网络诊断结果摘要："
Write-Output "======================================="
Write-Output "请查看详细结果文件：$resultFile"
Write-Output "======================================="

# 显示关键诊断结果摘要
$summary = Get-Content -Path $resultFile -Raw
if ($summary -match "DNS解析成功" -and $summary -match "TCP连接成功" -and $summary -match "HTTPS请求成功") {
    Write-Output "✅ 基本网络连接正常"
} else {
    Write-Output "❌ 网络连接存在问题，请查看详细报告"
}

