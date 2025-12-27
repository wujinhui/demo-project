# Simple GitHub connection fix script
$ErrorActionPreference = "Continue"

Write-Output "GitHub Connection Fix Tool"
Write-Output "==========================="

# Find Git executable
$gitExe = $null
$gitPaths = @(
    "D:\Git\bin\git.exe",
    "C:\Program Files\Git\bin\git.exe",
    "C:\Program Files (x86)\Git\bin\git.exe"
)

foreach ($path in $gitPaths) {
    if (Test-Path $path) {
        $gitExe = $path
        Write-Output "Found Git at: $gitExe"
        break
    }
}

if (-not $gitExe) {
    Write-Output "ERROR: Git not found! Please install Git."
    exit 1
}

# Fix 1: Remove proxy settings
Write-Output "\n1. Removing proxy settings..."
& "$gitExe" config --global --unset http.proxy 2>$null
& "$gitExe" config --global --unset https.proxy 2>$null
Write-Output "   Proxy settings removed."

# Fix 2: Increase timeout
Write-Output "\n2. Increasing Git timeout..."
& "$gitExe" config --global http.lowSpeedLimit 1000 2>$null
& "$gitExe" config --global http.lowSpeedTime 600 2>$null
& "$gitExe" config --global http.timeout 300 2>$null
Write-Output "   Timeout settings updated."

# Fix 3: Show current config
Write-Output "\n3. Current Git network config:"
& "$gitExe" config --global --list | Select-String -Pattern "http\.|https\."

Write-Output "\nFix completed! Try git commands again."
Write-Output "If problem persists, try:"
Write-Output "- Check firewall settings"
Write-Output "- Use SSH instead of HTTPS"
Write-Output "- Try GitHub mirrors"
