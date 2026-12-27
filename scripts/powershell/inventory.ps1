$node = 'vboxuser@10.0.2.4'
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
hostname; . /etc/os-release; echo $PRETTY_NAME; LC_ALL=C lscpu | grep '^Model name' | cut -d: -f2 | sed 's/^ *//'; nproc; LC_ALL=C free -b | awk '/^Mem:/{print $2}'; df -B1 --output=size,avail / | tail -n 1
'@
$r = ssh -o BatchMode=yes $node $cmd
if ($LASTEXITCODE -ne 0) { throw "SSH to $node failed" }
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

$win, $lin | Export-Csv inventory.csv -NoTypeInformation -Encoding UTF8
Import-Csv inventory.csv | Format-Table -AutoSize
