# ⚡ Windows Optimization & Debloat Script

[![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-blue?logo=powershell)](https://learn.microsoft.com/powershell/)
[![OS](https://img.shields.io/badge/Windows-10%20%2F%2011-0078D6?logo=windows)](https://www.microsoft.com/windows)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A clean, modular, **safe-by-default** PowerShell toolkit to strip Windows bloatware, kill telemetry, speed up boot, and squeeze maximum responsiveness out of older or low-spec PCs — with a full **`restore.ps1`** undo script.

---

## ✨ Features

### 🛡️ Safe by Default (`.\optimize.ps1`)
- **Automatic System Restore Point** created before any change
- **Bloatware Removal:** Cortana, Copilot, Bing Weather/News, Solitaire, Skype, Maps, YourPhone, 3D Viewer, Feedback Hub, Wallet, etc.
- **Background Services Cleanup:** Disables `WSearch` (Indexing), `DiagTrack` (Telemetry), `SysMain`, `DoSvc`, `Fax`, `MapsBroker`, `WerSvc`, `TabletInputService`, etc.
- **Telemetry Scheduled Tasks:** Disables `Microsoft Compatibility Appraiser`, `Consolidator`, `UsbCeip`, `DmClient`, etc.
- **Power, UI & Search:** Sets `High Performance` power plan, disables Background Apps, Game DVR, Transparency, and Bing Web Search in Start Menu.
- **Boot Speedup:** Sets `StartupDelayInMSec = 0`, `bcdedit /timeout 3`, `quietboot yes`, and reduced `hiberfil` for Fast Startup.
- **Temp Cleanup:** Clears `%TEMP%` and `C:\Windows\Temp`.

### ⚙️ Optional Advanced Flags
| Flag | What it does | Trade-off |
| :--- | :--- | :--- |
| `-RemoveStoreAndXbox` | Removes Microsoft Store, Xbox & Gaming Services | Breaks Store apps & Minecraft Bedrock |
| `-RemoveOneDrive` | Uninstalls OneDrive | No OneDrive cloud sync |
| `-DisableUpdates` | Disables Windows Update (`wuauserv`, `UsoSvc`, `WaaSMedicSvc`) | No automatic security updates |
| `-DisableDefender` | Disables Microsoft Defender via Policy *(requires Tamper Protection OFF)* | No built-in antivirus |
| `-DisableMitigations` | Disables Spectre/Meltdown CPU mitigations | **10–20% boost on older CPUs**, lower CPU isolation |
| `-All` | Enables all optional flags above | Maximum speed, minimum protection |
| `-DryRun` | Previews all actions without changing anything | Zero risk |

---

## 🚀 Quick Start

1. Open **PowerShell as Administrator**.
2. Allow local script execution (if needed):
   ```powershell
   Set-ExecutionPolicy Bypass -Scope Process -Force
   ```
3. Run the script:
   ```powershell
   # Safe optimizations only (recommended)
   .\optimize.ps1

   # Preview changes first
   .\optimize.ps1 -DryRun

   # Safe + Store/Xbox + OneDrive + Updates
   .\optimize.ps1 -RemoveStoreAndXbox -RemoveOneDrive -DisableUpdates

   # Full extreme mode
   .\optimize.ps1 -All
   ```
4. **Restart** (or Shut down & Power On for Fast Startup) to apply all changes.

---

## 🔄 Undo / Restore

Want to revert services, power plan, search, and policies back to Windows defaults?
```powershell
.\restore.ps1
```

---

## ⚠️ Disclaimer
Use `-DisableDefender`, `-DisableUpdates`, and `-DisableMitigations` at your own risk. Always keep a backup or use the built-in System Restore Point.
