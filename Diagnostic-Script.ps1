Set-ExecutionPolicy -ExecutionPolicy Unrestricted -Scope Process -Force

# change window size to fit text
# change window color

$pshost = Get-Host
$pswindow = $pshost.UI.RawUI

$newBufferSize = $pswindow.BufferSize
$newBufferSize.Width = 170
$newBufferSize.Height = 3000
$pswindow.BufferSize = $newBufferSize

$newWindowSize = $pswindow.WindowSize
$newWindowSize.Width = 170
$newWindowSize.Height = 50
$pswindow.WindowSize = $newWindowSize


$Host.UI.RawUI.BackgroundColor = "Black"
$Host.UI.RawUI.ForegroundColor = "White"

Clear-Host

$Host.UI.RawUI.WindowTitle = "Test Diagnostic Script"

# checks if script is running as admin
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
Write-Host "===== ===== ===== ===== ===== ===== ===== ===== ===== =====" -ForegroundColor Red
Write-Host "===== Script must be run as an Administrator =====" -ForegroundColor Red
Write-Host "===== Right-Click Start -> Terminal(Admin)   =====" -ForegroundColor Red
Write-Host "===== ===== ===== ===== ===== ===== ===== ===== ===== =====" -ForegroundColor Red
Write-Host ""
Write-Host "Press any key to exit the script.." -ForegroundColor Yellow
$null = $host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
Stop-Process -Id $PID -Force
}

function Write-Block {
    param (
        [Parameter(Mandatory)]
        [string]$Text,

        [ConsoleColor]$Color = 'White'
    )

    $width = $Host.UI.RawUI.WindowSize.Width
    $wrapped = $Text | Out-String -Width $width
    Write-Host $wrapped -ForegroundColor $Color
}


$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
		Diagnostic Information
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
===== ===== ===== ===== ===== ===== ===== ===== ===== =====

"@
Write-Block $header Green

$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Processor / CPU
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$CPUInfo = Get-CimInstance -ClassName Win32_Processor

Write-Host CPU: -NoNewline -ForegroundColor DarkGray
Write-Host $CPUInfo.Name
Write-Host Cores: -NoNewline -ForegroundColor DarkGray
Write-Host $CPUInfo.NumberOfCores
Write-Host CPU Clock Speed: -NoNewline -ForegroundColor DarkGray
Write-Host $CPUInfo.CurrentClockSpeed
Write-Host CPU Max Speed: -NoNewline -ForegroundColor DarkGray
Write-Host $CPUInfo.MaxClockSpeed
Write-Host ""  # Blank line between drives

$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Motherboard  and Bios
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$MoboInfo = Get-CimInstance -ClassName Win32_Baseboard
$BIOSInfo = Get-CimInstance -ClassName Win32_BIOS
$tpmInfo = Get-CimInstance -Namespace "Root\CIMv2\Security\MicrosoftTpm" -ClassName Win32_Tpm
$secureBootEnabled = Confirm-SecureBootUEFI
$tpmInfo_second = Get-Tpm

Write-Host Manufacturer: -NoNewline -ForegroundColor DarkGray
Write-Host $MoboInfo.Manufacturer
Write-Host Motherboard: -NoNewline -ForegroundColor DarkGray
Write-Host $MoboInfo.Product
Write-Host Manufacturer: -NoNewline -ForegroundColor DarkGray
Write-Host $BIOSInfo.Manufacturer
Write-Host Motherboard Model: -NoNewline -ForegroundColor DarkGray
Write-Host $BIOSInfo.Version
Write-Host TPM Enabled?: -NoNewline -ForegroundColor DarkGray
Write-Host  $secureBootEnabled 
Write-Host ""  # Blank line between drives

$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Operating System / OS
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$OSInfo = Get-CimInstance -ClassName Win32_OperatingSystem

Write-Host OS: -NoNewline -ForegroundColor DarkGray
Write-Host $OSInfo.Caption
Write-Host CPU Clock Speed: -NoNewline -ForegroundColor DarkGray
Write-Host $OSInfo.BuildNumber
Write-Host Version: -NoNewline -ForegroundColor DarkGray
Write-Host $OSInfo.Version
Write-Host Last Time Booted: -NoNewline -ForegroundColor DarkGray
Write-Host $OSInfo.LastBootUpTime
Write-Host Current Time: -NoNewline -ForegroundColor DarkGray
Write-Host $OSInfo.LocalDateTime
Write-Host ""  # Blank line between drives

$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Graphics Card / GPU
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$GPUInfo = Get-WmiObject -Class Win32_VideoController

Write-Host Graphics Card: -NoNewline -ForegroundColor DarkGray
Write-Host $GPUInfo.Name
Write-Host Driver Installed: -NoNewline -ForegroundColor DarkGray
Write-Host $GPUInfo.DriverVersion
Write-Host Driver Date: -NoNewline -ForegroundColor DarkGray
Write-Host $GPUInfo.DriverDate
Write-Host Resolution: -NoNewline -ForegroundColor DarkGray
Write-Host $GPUInfo.CurrentHorizontalResolution  x $GPUInfo.CurrentVerticalResolution
Write-Host Refresh Rate: -NoNewline -ForegroundColor DarkGray
Write-Host $GPUInfo.MaxRefreshRate
Write-Host ""  # Blank line between drives

$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Memory / RAM Devices
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$RAMInfo = Get-CimInstance Win32_PhysicalMemory
$StorageGB = ($RAMInfo | ForEach-Object { [math]::Round($_.Capacity / 1GB) }) -join " "

Write-Host Installed Slot: -NoNewline -ForegroundColor DarkGray
Write-Host $RAMInfo.DeviceLocator
Write-Host Manufacturer: -NoNewline -ForegroundColor DarkGray
Write-Host $RAMInfo.Manufacturer
Write-Host Speed: -NoNewline -ForegroundColor DarkGray
Write-Host $RAMInfo.Speed
Write-Host Capacity GB: -NoNewline -ForegroundColor DarkGray
Write-Host $StorageGB
Write-Host Model: -NoNewline -ForegroundColor DarkGray
Write-Host $RAMInfo.PartNumber
Write-Host ""  # Blank line between drives
$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Storage Devices
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$StorageInfo = Get-Volume | Where-Object DriveLetter
foreach ($drive in $StorageInfo) {
$SizeGB = [math]::Round($drive.Size / 1GB, 2)
$FreeGB = [math]::Round($drive.SizeRemaining / 1GB, 2)
Write-Host "Drive Letter: " -NoNewline -ForegroundColor DarkGray
Write-Host $drive.DriveLetter
Write-Host "File System: " -NoNewline -ForegroundColor DarkGray
Write-Host $drive.FileSystem
Write-Host "Drive Name: " -NoNewline -ForegroundColor DarkGray
Write-Host $drive.FriendlyName
Write-Host "Drive Health Status: " -NoNewline -ForegroundColor DarkGray
Write-Host $drive.HealthStatus
Write-Host "Capacity GB: " -NoNewline -ForegroundColor DarkGray
Write-Host $SizeGB
Write-Host "Free Space: " -NoNewline -ForegroundColor DarkGray
Write-Host $FreeGB
Write-Host ""  # Blank line between drives
}

$header = @"
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
	Power Supply
===== ===== ===== ===== ===== ===== ===== ===== ===== =====
"@
Write-Block $header Green

$powerEvents = Get-WinEvent -FilterHashtable @{
LogName = "System"
ID = 41,6008,109
StartTime = (Get-Date).AddDays(-14)
}

if ($powerEvents) {
Write-Host "Potential power-related issues detected:" -ForegroundColor Yellow
Write-Host "Unexpected shutdowns or power loss events were found." -ForegroundColor DarkGray
}
else {
Write-Host "No power-related critical events detected in the last 14 days." -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "NOTE:" -ForegroundColor Yellow
Write-Host "Power supply model, wattage, and age cannot be detected by Windows software." -ForegroundColor DarkGray
Write-Host "Diagnosis is based on system behavior and event history." -ForegroundColor DarkGray

$header = @"

===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== 
		Recent System Events
		Last 14 days
===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== 
"@

Write-Block $header DarkCyan

$filteredEvents = Get-WinEvent -FilterHashtable @{
    LogName   = 'System'
    StartTime = (Get-Date).AddDays(-14)
} -ErrorAction SilentlyContinue | Where-Object {

    $_.Id -in @(
     12,     #System startup (paired with 41 )
     41,     # Kernel-Power (unexpected shutdown)
     109,     # Kernel-Power thermal event
     6008,     # Unexpected restart
     1001,     # BugCheck (BSOD)
     7000,     # Service failed to start
     7031,     # Service terminated unexpectedly
     7034,     # Service crashed
     1000,     # Application crash
     1002      # Application hang
    )
}


foreach ($event in $filteredEvents) {

$block = @" 
- Event ID : $($event.Id) 
- Date / Time : $($event.TimeCreated) 
- Source : $($event.ProviderName) 

----- ----- ----- Brief Description ----- ----- ----- 
- $($event.Message) 

===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== ===== 
"@ 
Write-Block $block DarkCyan
}



