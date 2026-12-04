#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Windows 10/11 Optimization & Debloat Script
.DESCRIPTION
    Safely debloats Windows, disables telemetry/diagnostic tasks, optimizes power & boot,
    and optionally disables Windows Update, Defender, Store/Xbox, OneDrive, and CPU mitigations.
.EXAMPLE
    .\optimize.ps1
    Runs safe optimizations only (creates a Restore Point first).
.EXAMPLE
    .\optimize.ps1 -RemoveStoreAndXbox -RemoveOneDrive -DisableUpdates
    Runs safe optimizations plus selected optional modules.
.EXAMPLE
    .\optimize.ps1 -All
    Runs all optimizations including Defender, Updates, and CPU Mitigations.
.EXAMPLE
    .\optimize.ps1 -DryRun
    Previews actions without making any changes.
#>

[CmdletBinding()]
param(
    [switch]$RemoveStoreAndXbox,
    [switch]$RemoveOneDrive,
    [switch]$DisableUpdates,
    [switch]$DisableDefender,
    [switch]$DisableMitigations,
    [switch]$All,
    [switch]$DryRun
)

if ($All) {
    $RemoveStoreAndXbox = $true
    $RemoveOneDrive     = $true
    $DisableUpdates     = $true
    $DisableDefender    = $true
    $DisableMitigations = $true
}

function Write-Step {
    param([string]$Message)
    Write-Host "`n==> $Message" -ForegroundColor Cyan
}

function Write-Ok {
    param([string]$Message)
    Write-Host "  [OK] $Message" -ForegroundColor Green
}

function Write-Warn {
    param([string]$Message)
    Write-Host "  [WARN] $Message" -ForegroundColor Yellow
}

function Disable-ServiceList {
    param([string[]]$Services)
    foreach ($svc in $Services) {
        if ($DryRun) {
            Write-Ok "(DryRun) Would disable service: $svc"
            continue
        }
        if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
            Stop-Service -Name $svc -Force -ErrorAction SilentlyContinue
            Set-Service -Name $svc -StartupType Disabled -ErrorAction SilentlyContinue
            Write-Ok "Disabled service: $svc"
        }
    }
}

function Remove-AppxList {
    param([string[]]$Patterns)
    foreach ($pattern in $Patterns) {
        $pkgs = Get-AppxPackage -AllUsers $pattern -ErrorAction SilentlyContinue
        foreach ($pkg in $pkgs) {
            if ($DryRun) {
                Write-Ok "(DryRun) Would remove Appx: $($pkg.Name)"
                continue
            }
            Remove-AppxPackage -Package $pkg.PackageFullName -ErrorAction SilentlyContinue
            Write-Ok "Removed Appx: $($pkg.Name)"
        }
        if (-not $DryRun) {
            Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue |
                Where-Object DisplayName -like $pattern |
                Remove-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Out-Null
        }
    }
}

function Set-RegDword {
    param(
        [string]$Path,
        [string]$Name,
        [int]$Value
    )
    if ($DryRun) {
        Write-Ok "(DryRun) Would set $Path\$Name = $Value"
        return
    }
    if (-not (Test-Path $Path)) {
        New-Item -Path $Path -Force | Out-Null
    }
    Set-ItemProperty -Path $Path -Name $Name -Value $Value -Type DWord -Force
    Write-Ok "Set $Name = $Value"
}

# 1. System Restore Point
Write-Step "Creating System Restore Point"
if ($DryRun) {
    Write-Ok "(DryRun) Would create Restore Point 'BeforeWindowsOptimization'"
} else {
    try {
        Enable-ComputerRestore -Drive "$env:SystemDrive\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "BeforeWindowsOptimization" -RestorePointType "MODIFY_SETTINGS" -ErrorAction Stop
        Write-Ok "Restore Point created."
    } catch {
        Write-Warn "Could not create Restore Point (may be disabled or recently created): $($_.Exception.Message)"
    }
}

# 2. Safe Debloat (UWP Bloatware)
Write-Step "Removing Preinstalled Bloatware"
$safeBloat = @(
    "*Microsoft.549981C3F5F10*", # Cortana
    "*Microsoft.Copilot*",
    "*Microsoft.Bing*",
    "*Microsoft.GetHelp*",
    "*Microsoft.Getstarted*",
    "*Microsoft.Microsoft3DViewer*",
    "*Microsoft.MicrosoftOfficeHub*",
    "*Microsoft.MicrosoftSolitaireCollection*",
    "*Microsoft.MixedReality.Portal*",
    "*Microsoft.MSPaint*",
    "*Microsoft.Office.OneNote*",
    "*Microsoft.People*",
    "*Microsoft.SkypeApp*",
    "*Microsoft.Wallet*",
    "*Microsoft.Messaging*",
    "*Microsoft.OneConnect*",
    "*Microsoft.Print3D*",
    "*Microsoft.WindowsFeedbackHub*",
    "*Microsoft.WindowsMaps*",
    "*Microsoft.WindowsSoundRecorder*",
    "*Microsoft.YourPhone*",
    "*Microsoft.ZuneMusic*",
    "*Microsoft.ZuneVideo*"
)
Remove-AppxList -Patterns $safeBloat

# 3. Safe Services Cleanup
Write-Step "Disabling Unnecessary Background Services"
$safeServices = @(
    "WSearch", "DiagTrack", "dmwappushservice", "WerSvc", "MapsBroker",
    "Fax", "WalletService", "RetailDemo", "RemoteRegistry",
    "SysMain", "DoSvc", "DPS", "WdiServiceHost", "WdiSystemHost", "PcaSvc",
    "WbioSrvc", "RmSvc", "BthAvctpSvc", "WpnService", "SEMgrSvc",
    "TabletInputService", "lfsvc", "TrkWks", "CDPSvc"
)
Disable-ServiceList -Services $safeServices

# 4. Telemetry & Diagnostic Scheduled Tasks
Write-Step "Disabling Telemetry & Diagnostic Scheduled Tasks"
$tasks = @(
    "\Microsoft\Windows\Application Experience\Microsoft Compatibility Appraiser",
    "\Microsoft\Windows\Application Experience\ProgramDataUpdater",
    "\Microsoft\Windows\Application Experience\StartupAppTask",
    "\Microsoft\Windows\Application Experience\PcaPatchDbTask",
    "\Microsoft\Windows\Customer Experience Improvement Program\Consolidator",
    "\Microsoft\Windows\Customer Experience Improvement Program\UsbCeip",
    "\Microsoft\Windows\Autochk\Proxy",
    "\Microsoft\Windows\Diagnosis\RecommendedTroubleshootingScanner",
    "\Microsoft\Windows\Diagnosis\Scheduled",
    "\Microsoft\Windows\DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector",
    "\Microsoft\Windows\Feedback\Siuf\DmClient",
    "\Microsoft\Windows\Feedback\Siuf\DmClientOnScenarioDownload",
    "\Microsoft\Windows\Maps\MapsToastTask",
    "\Microsoft\XblGameSave\XblGameSaveTask"
)
foreach ($t in $tasks) {
    $path = (Split-Path $t -Parent) + "\"
    $name = Split-Path $t -Leaf
    if ($DryRun) {
        Write-Ok "(DryRun) Would disable task: $t"
    } else {
        Disable-ScheduledTask -TaskPath $path -TaskName $name -ErrorAction SilentlyContinue | Out-Null
        Write-Ok "Disabled task: $name"
    }
}

# 5. Power Plan, UI & Search Tweaks
Write-Step "Applying Power, UI, and Search Optimizations"
if (-not $DryRun) {
    powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c 2>$null
    Write-Ok "Power Plan set to High Performance"
} else {
    Write-Ok "(DryRun) Would set Power Plan to High Performance"
}
Set-RegDword -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -Value 1
Set-RegDword -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR" -Name "AppCaptureEnabled" -Value 0
Set-RegDword -Path "HKCU:\System\GameConfigStore" -Name "GameDVR_Enabled" -Value 0
Set-RegDword -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "EnableTransparency" -Value 0
Set-RegDword -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -Value 0
Set-RegDword -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -Value 1

# 6. Boot Optimization
Write-Step "Optimizing Boot & Startup Delay"
Set-RegDword -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Name "StartupDelayInMSec" -Value 0
if (-not $DryRun) {
    powercfg /h /type reduced 2>$null
    bcdedit /timeout 3 2>$null | Out-Null
    bcdedit /set quietboot yes 2>$null | Out-Null
    Write-Ok "Reduced hiberfil (Fast Startup), set boot timeout 3s, enabled quietboot"
} else {
    Write-Ok "(DryRun) Would configure reduced hiberfil, timeout 3s, quietboot"
}

# 7. Temp Cleanup
Write-Step "Cleaning Temporary Files"
if (-not $DryRun) {
    Remove-Item "$env:TEMP\*" -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item "C:\Windows\Temp\*" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Ok "Cleaned user and system Temp folders"
} else {
    Write-Ok "(DryRun) Would clean $env:TEMP and C:\Windows\Temp"
}

# --- OPTIONAL MODULES ---

if ($RemoveStoreAndXbox) {
    Write-Step "Optional: Removing Microsoft Store & Xbox/Gaming"
    Remove-AppxList -Patterns @("*Microsoft.WindowsStore*", "*Microsoft.StorePurchaseApp*", "*Microsoft.Xbox*", "*Microsoft.GamingApp*", "*Microsoft.GamingServices*")
    Disable-ServiceList -Services @("InstallService", "GamingServices", "GamingServicesNet", "GameInputRedistService", "XboxService")
}

if ($RemoveOneDrive) {
    Write-Step "Optional: Uninstalling OneDrive"
    if (-not $DryRun) {
        taskkill /f /im OneDrive.exe 2>$null | Out-Null
        if (Test-Path "$env:SystemRoot\SysWOW64\OneDriveSetup.exe") {
            & "$env:SystemRoot\SysWOW64\OneDriveSetup.exe" /uninstall
        } elseif (Test-Path "$env:SystemRoot\System32\OneDriveSetup.exe") {
            & "$env:SystemRoot\System32\OneDriveSetup.exe" /uninstall
        }
        Write-Ok "OneDrive uninstalled"
    } else {
        Write-Ok "(DryRun) Would uninstall OneDrive"
    }
}

if ($DisableUpdates) {
    Write-Step "Optional: Disabling Windows Update"
    Disable-ServiceList -Services @("wuauserv", "UsoSvc", "WaaSMedicSvc")
    Set-RegDword -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "NoAutoUpdate" -Value 1
}

if ($DisableDefender) {
    Write-Step "Optional: Disabling Microsoft Defender (Requires Tamper Protection OFF)"
    $mp = Get-MpComputerStatus -ErrorAction SilentlyContinue
    if ($mp -and $mp.IsTamperProtected) {
        Write-Warn "Tamper Protection is ON. Turn it off in Windows Security first, then re-run."
    } else {
        $defPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender"
        Set-RegDword -Path $defPath -Name "DisableAntiSpyware" -Value 1
        Set-RegDword -Path "$defPath\Real-Time Protection" -Name "DisableRealtimeMonitoring" -Value 1
        Set-RegDword -Path "$defPath\Real-Time Protection" -Name "DisableBehaviorMonitoring" -Value 1
        Set-RegDword -Path "$defPath\Real-Time Protection" -Name "DisableOnAccessProtection" -Value 1
        Set-RegDword -Path "$defPath\Real-Time Protection" -Name "DisableScanOnRealtimeEnable" -Value 1
    }
}

if ($DisableMitigations) {
    Write-Step "Optional: Disabling Spectre/Meltdown CPU Mitigations"
    $mmPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management"
    Set-RegDword -Path $mmPath -Name "FeatureSettingsOverride" -Value 3
    Set-RegDword -Path $mmPath -Name "FeatureSettingsOverrideMask" -Value 3
}

Write-Host "`nOptimization complete! Restart your PC for all changes to take effect." -ForegroundColor Green
