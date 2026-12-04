#Requires -RunAsAdministrator
<#
.SYNOPSIS
    Reverts optimizations made by optimize.ps1 back to Windows defaults.
#>

Write-Host "==> Restoring Windows Services..." -ForegroundColor Cyan
$manualServices = @(
    "WSearch", "DiagTrack", "dmwappushservice", "WerSvc", "MapsBroker",
    "SysMain", "DoSvc", "DPS", "WdiServiceHost", "WdiSystemHost", "PcaSvc",
    "WbioSrvc", "RmSvc", "BthAvctpSvc", "WpnService", "SEMgrSvc",
    "TabletInputService", "lfsvc", "TrkWks", "CDPSvc",
    "InstallService", "wuauserv", "UsoSvc"
)
foreach ($svc in $manualServices) {
    if (Get-Service -Name $svc -ErrorAction SilentlyContinue) {
        Set-Service -Name $svc -StartupType Manual -ErrorAction SilentlyContinue
    }
}
Set-Service -Name "WSearch" -StartupType Automatic -ErrorAction SilentlyContinue
Set-Service -Name "SysMain" -StartupType Automatic -ErrorAction SilentlyContinue

Write-Host "==> Restoring Power Plan & UI Defaults..." -ForegroundColor Cyan
powercfg /setactive 381b4222-f694-41f0-9685-ff5bb260df2e 2>$null # Balanced
Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" -Name "GlobalUserDisabled" -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" -Name "BingSearchEnabled" -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKCU:\Software\Policies\Microsoft\Windows\Explorer" -Name "DisableSearchBoxSuggestions" -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Serialize" -Name "StartupDelayInMSec" -ErrorAction SilentlyContinue

Write-Host "==> Removing Defender, Update & Mitigation Policies..." -ForegroundColor Cyan
Remove-Item -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" -Recurse -Force -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows Defender" -Name "DisableAntiSpyware" -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "NoAutoUpdate" -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "FeatureSettingsOverride" -ErrorAction SilentlyContinue
Remove-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Memory Management" -Name "FeatureSettingsOverrideMask" -ErrorAction SilentlyContinue

Write-Host "`nRestore complete! Please restart your PC." -ForegroundColor Green
