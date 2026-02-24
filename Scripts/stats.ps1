#!/usr/bin/env pwsh

function Get-SystemInfo {
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor
  $board = Get-CimInstance Win32_BaseBoard
  $uptime = (Get-Date) - $os.LastBootUpTime
  $uptimeStr = "{0}d {1}h {2}m" -f $uptime.Days, $uptime.Hours, $uptime.Minutes
  Write-Host "[System]" -ForegroundColor Cyan
  Write-Host "  Model:    $($cpu.Name)"
  Write-Host "  Board:    $($board.Manufacturer) $($board.Product)"
  Write-Host "  Cores:    $($cpu.NumberOfCores) Cores / $($cpu.ThreadCount) Threads"
  Write-Host "  Awake:    $uptimeStr"
}

function Get-MemoryInfo {
  $os = Get-CimInstance Win32_OperatingSystem
  $totalMem = [Math]::Round($os.TotalVisibleMemorySize / 1MB, 2)
  $freeMem = [Math]::Round($os.FreePhysicalMemory / 1MB, 2)
  Write-Host "`n[Memory]" -ForegroundColor Cyan
  Write-Host "  Total:    $totalMem GB"
  Write-Host "  Free:     $freeMem GB"
}

function Get-DiskInfo {
  $disks = Get-CimInstance Win32_LogicalDisk -Filter "DriveType = 3"
  Write-Host "`n[Disk]" -ForegroundColor Cyan
  foreach ($disk in $disks) {
    $totalGB = [Math]::Round($disk.Size / 1GB, 2)
    $freeGB = [Math]::Round($disk.FreeSpace / 1GB, 2)
    $usedGB = [Math]::Round($totalGB - $freeGB, 2)
    $usedPercent = if ($totalGB -gt 0) { [Math]::Round(($usedGB / $totalGB) * 100) } else { 0 }
    Write-Host "  Mount:    $($disk.DeviceID)"
    Write-Host "  Usage:    $usedPercent%"
    Write-Host "  Storage:  $usedGB GB used / $totalGB GB total ($freeGB GB free)"
  }
}

function Get-GpuInfo {
  $gpu = Get-CimInstance Win32_VideoController
  Write-Host "`n[GPU]" -ForegroundColor Cyan
  foreach ($g in $gpu) {
    Write-Host "  Name:     $($g.Name)"
    Write-Host "  Driver:   $($g.DriverVersion)"
  }
}

function Get-ThermalInfo {
  Write-Host "`n[Thermal]" -ForegroundColor Cyan
  $temp = Get-CimInstance -Namespace root/wmi -ClassName MsAcpi_ThermalZoneTemperature -ErrorAction SilentlyContinue
  if ($temp) {
    foreach ($t in $temp) {
      $celsius = [Math]::Round(($t.CurrentTemperature / 10) - 273.15, 1)
      Write-Host "  Sensor:   $celsius°C"
    }
  } else {
    Write-Host "  [!] No ACPI thermal data returned." -ForegroundColor Gray
  }
}
#!/usr/bin/env pwsh

function Get-PciInfo {
  $pciDevices = Get-CimInstance Win32_PnPEntity | Where-Object { $_.DeviceID -like "PCI*" }

  Write-Host "Slot/ID`t`tManufacturer`t`tName" -ForegroundColor Cyan
  Write-Host "-------`t`t------------`t`t----" -ForegroundColor Gray

  foreach ($dev in $pciDevices) {
    $id = $dev.DeviceID -split "\\" | Select-Object -Index 1
    $manufacturer = if ($dev.Manufacturer) { $dev.Manufacturer } else { "Unknown" }

    Write-Host "$id`t" -NoNewline -ForegroundColor Yellow
    Write-Host "$manufacturer`t`t" -NoNewline -ForegroundColor White
    Write-Host "$($dev.Name)" -ForegroundColor Gray
  }
}

function Get-UsbInfo {
  $usbDevices = Get-CimInstance Win32_PnPEntity | Where-Object { $_.DeviceID -like "*USB*" }

  Write-Host "VID/PID`t`t`tStatus`t`tName" -ForegroundColor Cyan
  Write-Host "-------`t`t`t------`t`t----" -ForegroundColor Gray

  foreach ($dev in $usbDevices) {
    # Extract VID and PID using regex
    if ($dev.DeviceID -match 'VID_([0-9A-F]{4})&PID_([0-9A-F]{4})') {
      $idString = "ID $($Matches[1]):$($Matches[2])"
    } else {
      $idString = "ID [Generic]   "
    }

    $status = if ($dev.Status -eq "OK") { "Active" } else { "Error " }
    $sColor = if ($dev.Status -eq "OK") { "Green" } else { "Red" }

    Write-Host "$idString`t" -NoNewline -ForegroundColor Yellow
    Write-Host "$status`t`t" -NoNewline -ForegroundColor $sColor
    Write-Host "$($dev.Name)" -ForegroundColor White
  }
}

function Get-DriveInfo {
  $disks = Get-PhysicalDisk | Sort-Object DeviceId

  Write-Host "ID`tType`tHealth`tSize`t`tModel" -ForegroundColor Cyan
  Write-Host "--`t----`t------`t----`t`t-----" -ForegroundColor Gray

  foreach ($d in $disks) {
    $hColor = if ($d.HealthStatus -eq 'Healthy') { "Green" } else { "Red" }
    $type = $d.MediaType
    if ($d.BusType -eq 'NVMe') { $type = "NVMe" }

    $sizeGB = [Math]::Round($d.Size / 1GB, 0)

    Write-Host "$($d.DeviceId)`t" -NoNewline -ForegroundColor Yellow
    Write-Host "$type`t" -NoNewline -ForegroundColor White
    Write-Host "$($d.HealthStatus)`t" -NoNewline -ForegroundColor $hColor
    Write-Host "$sizeGB GB`t`t" -NoNewline -ForegroundColor White
    Write-Host "$($d.FriendlyName)" -ForegroundColor Gray
  }
}

Write-Host "`n--- System Details ---" -ForegroundColor Yellow
Get-SystemInfo
Get-MemoryInfo
Get-GpuInfo
Get-DiskInfo
Get-DriveInfo
Get-PciInfo
Get-UsbInfo
Get-ThermalInfo

Write-Host
