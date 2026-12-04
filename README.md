# WindowsOptimizationScript

PowerShell scripts to debloat Windows 10/11, cut background noise, and speed up boot times. Tested on a 1st-gen Core i3-550 with 8GB DDR3 RAM (10s boot, ~1GB idle RAM).

[Watch the 30s launch video](assets/launch.mp4)

![Task Manager after optimization](assets/task-manager.png)

## Usage

Run PowerShell as Administrator:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force

# Safe defaults (creates a restore point first)
.\optimize.ps1

# Preview without changing anything
.\optimize.ps1 -DryRun

# Include optional flags
.\optimize.ps1 -RemoveStoreAndXbox -RemoveOneDrive -DisableUpdates

# Everything
.\optimize.ps1 -All
```

## What it does

By default (`.\optimize.ps1`):
- Creates a System Restore Point (`BeforeWindowsOptimization`)
- Removes preinstalled bloatware (Cortana, Copilot, Bing, Solitaire, Skype, Wallet, Maps, YourPhone, etc.)
- Disables telemetry & unnecessary services (`WSearch`, `DiagTrack`, `SysMain`, `DoSvc`, `Fax`, `WerSvc`, `MapsBroker`, `TabletInputService`, etc.)
- Disables telemetry scheduled tasks (`Compatibility Appraiser`, `Consolidator`, `UsbCeip`, `DmClient`)
- Sets High Performance power plan, disables Start Menu Bing search, Game DVR, and transparency
- Removes login startup delay (`StartupDelayInMSec = 0`), sets boot timeout to 3s, enables `quietboot` and reduced `hiberfil`
- Cleans `%TEMP%` and `C:\Windows\Temp`

Optional flags:
- `-RemoveStoreAndXbox` — removes Microsoft Store, Xbox, and Gaming Services (breaks Store apps and Minecraft Bedrock)
- `-RemoveOneDrive` — uninstalls OneDrive
- `-DisableUpdates` — disables `wuauserv`, `UsoSvc`, `WaaSMedicSvc`, and `NoAutoUpdate`
- `-DisableDefender` — disables Defender via policy (requires Tamper Protection turned off first)
- `-DisableMitigations` — disables Spectre/Meltdown mitigations (faster on older CPUs, lower isolation)

## Revert

To restore services, power plan, search, and policies back to defaults:

```powershell
.\restore.ps1
```
