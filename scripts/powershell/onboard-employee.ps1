param(
    [Parameter(Mandatory = $true)]
    [string]$Username,
    [string]$Role = "devs",
    [string]$LinuxUser = "vita",
    [string]$LinuxHost = "192.168.56.10",
    [switch]$LocalOnly
)

$ErrorActionPreference = "Stop"
if ($Username -cnotmatch '^[a-z_][a-z0-9_-]{1,19}$' -or $Role -notmatch '^[a-z]+$') {
    throw "Use a lowercase login and a single role name."
}
$ScriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$WinScript = Join-Path $ScriptRoot "onboard-windows.ps1"
$LinuxScript = Join-Path (Split-Path -Parent $ScriptRoot) "bash\onboard-linux.sh"

Write-Host "=== [1/2] Running Windows Node Onboarding ===" -ForegroundColor Cyan
& $WinScript -Username $Username -Role $Role

if ($LocalOnly) {
    Write-Host "=== [SKIP] LocalOnly set; skipping remote Linux SSH step ===" -ForegroundColor Yellow
    exit 0
}

if (-not (Test-Path $LinuxScript)) {
    throw "[ERROR] Linux script not found at $LinuxScript"
}

Write-Host "=== [2/2] Running Linux Node Onboarding via SSH ($LinuxUser@$LinuxHost) ===" -ForegroundColor Cyan
$ErrorActionPreference = "Continue"
scp $LinuxScript "$LinuxUser@${LinuxHost}:onboard-linux.sh"
if ($LASTEXITCODE -ne 0) {
    throw "[ERROR] Failed to copy onboard-linux.sh to $LinuxUser@$LinuxHost via SCP."
}
ssh -t "$LinuxUser@$LinuxHost" "sudo bash ./onboard-linux.sh $Username $Role"
if ($LASTEXITCODE -ne 0) {
    throw "[ERROR] Remote Linux onboarding failed on $LinuxHost."
}
$ErrorActionPreference = "Stop"
Write-Host "=== [SUCCESS] Employee $Username ($Role) onboarded on BOTH nodes ===" -ForegroundColor Green
