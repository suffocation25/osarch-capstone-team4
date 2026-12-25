param(
    [Parameter(Mandatory = $true)]
    [string]$Username,
    [string]$Role = "devs",
    [string]$InitialPassword = "PixelSteppe2026!"
)

$ErrorActionPreference = "Stop"

$CleanUser = $Username.Trim().ToLower()
$RoleKey = $Role.Trim().ToLower()

if ($CleanUser -notmatch "^[a-z_][a-z0-9_-]{1,19}$") {
    throw "[ERROR] Invalid username: $CleanUser (use 2-20 chars: a-z, 0-9, _, -)"
}

switch -Regex ($RoleKey) {
    "^(dev|devs|developer)$" { $GroupName = "devs" }
    "^(designer|designers|design)$" { $GroupName = "designers" }
    "^(staff|pm|sales|founder|office)$" { $GroupName = "staff" }
    default { throw "[ERROR] Unknown role: $Role (allowed: devs, designers, staff)" }
}

$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw "[ERROR] Please run PowerShell as Administrator to manage local accounts and NTFS ACLs."
}

$LogDir = "C:\PixelSteppe\Logs"
New-Item -ItemType Directory -Path $LogDir -Force | Out-Null
$LogFile = Join-Path $LogDir "onboarding.log"

function Write-OnboardLog([string]$Message) {
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$ts] [WINDOWS] $Message"
    Write-Host $entry
    Add-Content -Path $LogFile -Value $entry -Encoding UTF8
}

$grp = Get-LocalGroup -Name $GroupName -ErrorAction SilentlyContinue
if ($null -eq $grp) {
    $grp = New-LocalGroup -Name $GroupName -Description "Pixel Steppe Studio role group: $GroupName"
    Write-OnboardLog "[OK] Created local group $GroupName."
} else {
    Write-OnboardLog "[SKIP] Local group $GroupName already exists."
}

$usr = Get-LocalUser -Name $CleanUser -ErrorAction SilentlyContinue
if ($null -eq $usr) {
    $secPass = ConvertTo-SecureString -String $InitialPassword -AsPlainText -Force
    $usr = New-LocalUser -Name $CleanUser -Password $secPass -FullName "Pixel Steppe - $CleanUser" -Description "Role: $GroupName"
    Write-OnboardLog "[OK] Created local user $CleanUser."
} else {
    Write-OnboardLog "[SKIP] Local user $CleanUser already exists."
}

$existingMembers = @(Get-LocalGroupMember -Group $GroupName -ErrorAction SilentlyContinue)
$alreadyMember = $false
foreach ($m in $existingMembers) {
    if ($m.SID.Value -eq $usr.SID.Value) {
        $alreadyMember = $true
    }
}
if (-not $alreadyMember) {
    Add-LocalGroupMember -Group $GroupName -Member $usr.SID
    Write-OnboardLog "[OK] Added $CleanUser to local group $GroupName."
} else {
    Write-OnboardLog "[SKIP] $CleanUser is already a member of $GroupName."
}

$UserDir = "C:\PixelSteppe\Users\$CleanUser"
$SharedDir = "C:\PixelSteppe\Shared\$GroupName"

if (-not (Test-Path $UserDir)) {
    New-Item -ItemType Directory -Path $UserDir -Force | Out-Null
    Write-OnboardLog "[OK] Created personal folder $UserDir."
} else {
    Write-OnboardLog "[SKIP] Personal folder $UserDir already exists."
}

if (-not (Test-Path $SharedDir)) {
    New-Item -ItemType Directory -Path $SharedDir -Force | Out-Null
    Write-OnboardLog "[OK] Created shared role folder $SharedDir."
} else {
    Write-OnboardLog "[SKIP] Shared role folder $SharedDir already exists."
}

$inherit = [System.Security.AccessControl.InheritanceFlags]"ContainerInherit, ObjectInherit"
$prop = [System.Security.AccessControl.PropagationFlags]::None
$rights = [System.Security.AccessControl.FileSystemRights]::Modify
$allow = [System.Security.AccessControl.AccessControlType]::Allow

$userAcl = Get-Acl -Path $UserDir
$userRule = New-Object System.Security.AccessControl.FileSystemAccessRule($usr.SID, $rights, $inherit, $prop, $allow)
$userAcl.SetAccessRule($userRule)
Set-Acl -Path $UserDir -AclObject $userAcl

$sharedAcl = Get-Acl -Path $SharedDir
$groupRule = New-Object System.Security.AccessControl.FileSystemAccessRule($grp.SID, $rights, $inherit, $prop, $allow)
$sharedAcl.SetAccessRule($groupRule)
Set-Acl -Path $SharedDir -AclObject $sharedAcl

Write-OnboardLog "[DONE] NTFS Modify rights ensured and onboarding completed for $CleanUser (group: $GroupName)."
exit 0
