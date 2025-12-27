# GitHub连接修复验证脚本
$ErrorActionPreference = "Continue"

Write-Output "GitHub Connection Verification Tool"
Write-Output "==================================="

# Find Git executable
$gitExe = $null
$gitPaths = @(
    "D:\Git\bin\git.exe",
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files (x86)\Git\bin\git.exe",
    "$env:USERPROFILE\AppData\Local\Programs\Git\bin\git.exe"
)

foreach ($path in $gitPaths) {
    if (Test-Path $path) {
        $gitExe = $path
        Write-Output "Found Git at: $gitExe"
        break
    }
}

if (-not $gitExe) {
    Write-Output "ERROR: Git not found! Please install Git first."
    exit 1
}

Write-Output "\nStarting verification tests..."

# Test 1: Git version
Write-Output "\n1. Git Version Check:"
& "$gitExe" --version

# Test 2: Network connectivity to GitHub
Write-Output "\n2. GitHub Network Test:"
try {
    Write-Output "   Testing DNS resolution..."
    $dns = Resolve-DnsName -Name github.com -Type A -TimeoutSeconds 10 -ErrorAction Stop
    Write-Output "   ✅ DNS resolved: $($dns.IPAddress[0])"
    
    Write-Output "   Testing TCP connection to port 443..."
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $tcpClient.ConnectTimeout = 10000
    $tcpClient.Connect($dns.IPAddress[0], 443)
    Write-Output "   ✅ TCP connection successful!"
    $tcpClient.Close()
} catch {
    Write-Output "   ❌ Network test failed: $($_.Exception.Message)"
}

# Test 3: Git network config
Write-Output "\n3. Git Network Configuration:"
& "$gitExe" config --global --list | Select-String -Pattern "http\.|https\." 2>$null
if ($LASTEXITCODE -ne 0) {
    Write-Output "   No HTTP/HTTPS config found"
}

# Test 4: Git fetch from GitHub (if in a repository)
Write-Output "\n4. Git Fetch Test (if in repository):"
if (Test-Path ".git") {
    Write-Output "   Testing git fetch..."
    & "$gitExe" fetch origin --quiet 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Output "   ✅ Git fetch successful!"
    } else {
        Write-Output "   ❌ Git fetch failed. Check network or permissions."
    }
} else {
    Write-Output "   Not in a Git repository, skipping fetch test."
}

Write-Output "\nVerification complete!"
Write-Output "\nIf tests passed, your GitHub connection should be working now."
Write-Output "If still having issues, try these options:"
Write-Output "1. Use SSH instead of HTTPS:"
Write-Output "   git remote set-url origin git@github.com:username/repo.git"
Write-Output "2. Try a GitHub mirror:"
Write-Output "   git remote set-url origin https://github.com.cnpmjs.org/username/repo.git"
Write-Output "3. Check server firewall settings"
Write-Output "4. Contact your network administrator"
