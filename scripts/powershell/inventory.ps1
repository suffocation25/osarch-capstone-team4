param([string]$Node = 'vita@192.168.56.10')
$ErrorActionPreference = 'Stop'
$report = Join-Path $PSScriptRoot 'inventory.csv'
$inv = [cultureinfo]::InvariantCulture
function ToGB($bytes) { [math]::Round([double]$bytes / 1GB, 1).ToString($inv) }

# Windows
$os   = Get-CimInstance Win32_OperatingSystem
$cpu  = @(Get-CimInstance Win32_Processor)
$cs   = Get-CimInstance Win32_ComputerSystem
$disk = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"

$win = [pscustomobject]@{
    hostname      = $env:COMPUTERNAME
    os            = $os.Caption
    cpu           = $cpu[0].Name.Trim()
    cores         = ($cpu | Measure-Object NumberOfLogicalProcessors -Sum).Sum
    ram_gb        = ToGB $cs.TotalPhysicalMemory
    disk_total_gb = ToGB $disk.Size
    disk_free_gb  = ToGB $disk.FreeSpace
}

# Linux (over SSH)
$cmd = @'
hostname; . /etc/os-release; echo $PRETTY_NAME; awk -F ': *' '/^model name/{print $2; exit}' /proc/cpuinfo; nproc; LC_ALL=C free -b | awk '/^Mem:/{print $2}'; df -B1 --output=size,avail / | tail -n 1
'@
$r = ssh -o BatchMode=yes $node $cmd
if ($LASTEXITCODE -ne 0) { throw "SSH to $node failed" }
if ($r.Count -ne 6 -or $r[3] -notmatch '^[1-9][0-9]*$' -or
    $r[4] -notmatch '^[0-9]+$' -or $r[5] -notmatch '^\s*[0-9]+\s+[0-9]+\s*$') {
    throw 'Unexpected Linux output. Check CPU, RAM and root filesystem.'
}
$d = -split $r[5]

$lin = [pscustomobject]@{
    hostname      = $r[0]
    os            = $r[1]
    cpu           = $r[2]
    cores         = $r[3]
    ram_gb        = ToGB $r[4]
    disk_total_gb = ToGB $d[0]
    disk_free_gb  = ToGB $d[1]
}

foreach ($row in @($win, $lin)) {
    foreach ($field in $row.PSObject.Properties) {
        if ([string]::IsNullOrWhiteSpace([string]$field.Value)) { throw "Missing field: $($field.Name)" }
    }
    if ([double]::Parse($row.ram_gb, $inv) -le 0 -or [double]::Parse($row.disk_total_gb, $inv) -le 0) {
        throw 'Invalid memory or disk capacity.'
    }
}
$win, $lin | Export-Csv -LiteralPath $report -NoTypeInformation -Encoding UTF8
$rows = @(Import-Csv -LiteralPath $report)
if ($rows.Count -ne 2 -or $rows[0].hostname -eq $rows[1].hostname) { throw 'Expected two different hosts.' }
$rows | Format-List *
Write-Host "[PASS] Two hosts saved to $report"
