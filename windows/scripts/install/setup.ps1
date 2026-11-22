# Add exact WinGet package IDs here.
$PackageIds = @(
    "Waterfox.Waterfox"
    "Google.Chrome"
    "Mozilla.Thunderbird"
    "smartfrigde.Legcord"
    "Fluxer.Fluxer"
    "Element.Element"
    "VideoLAN.VLC"
    "KeePassXCTeam.KeePassXC"
    "Bitwarden.Bitwarden"
    "7zip.7zip"
    "Foxit.FoxitReader"
    "JesseDuffield.lazygit"
    "VSCodium.VSCodium"
    "Devolutions.UniGetUI"
    "Open-Shell.Open-Shell-Menu"
    "Microsoft.DotNet.DesktopRuntime.6"
)

$ErrorActionPreference = "Stop"

# Check whether WinGet is already available.
$winget = Get-Command winget -ErrorAction SilentlyContinue

if (-not $winget) {
    Write-Host "WinGet isn't available. Trying to install it..."

    try {
        # Install the Microsoft WinGet management module for this user.
        if (-not (Get-Module -ListAvailable -Name Microsoft.WinGet.Client)) {
            Install-Module Microsoft.WinGet.Client `
                -Scope CurrentUser `
                -Force `
                -Repository PSGallery
        }

        Import-Module Microsoft.WinGet.Client -Force
        Repair-WinGetPackageManager -AllUsers
    }
    catch {
        throw "Couldn't install WinGet automatically. Install or update 'App Installer' from the Microsoft Store, then run this script again. Details: $_"
    }

    # Refresh PATH lookup after installation.
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "WinGet was installed but isn't available in this PowerShell session. Close and reopen PowerShell, then run the script again."
    }
}

foreach ($id in $PackageIds) {
    Write-Host "`nInstalling $id..."

    & $winget.Source install `
        --id $id `
        --exact `
        --accept-package-agreements `
        --accept-source-agreements

    if ($LASTEXITCODE -ne 0) {
        Write-Warning "Installation failed for $id (exit code $LASTEXITCODE)."
    }
}

Write-Host "`nFinished."


                Write-Host "`n--- Apply Tweaks ---" -ForegroundColor Green
                # Enable Dark Mode
                New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "AppsUseLightTheme" -Value 0 -PropertyType DWORD -Force
                New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" -Name "SystemUsesLightTheme" -Value 0 -PropertyType DWORD -Force

                # Move Start Menu to the left
                New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "TaskbarAl" -Value 0 -PropertyType DWORD -Force

                # Change Explorer View Mode to Compact
                New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "UseCompactMode" -Value 1 -PropertyType DWORD -Force

                # Set Explorer to Open This PC First
                New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "LaunchTo" -Value 1 -PropertyType DWORD -Force

                # Show File Extensions
                New-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0 -PropertyType DWORD -Force

                # Don't hide file types for known files
                Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "HideFileExt" -Value 0

                # Do not show recent folders in Quick Access
                Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowRecent" -Value 0

                # Do not show recent files
                Set-ItemProperty -Path "HKLM:\Software\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowFrequent" -Value 0

                # Hide Search Box
                Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Search" -Name "SearchBoxTaskbarMode" -Value 0 -Type DWord -Force

                # Hardware Bypass
                Set-ItemProperty -Path "HKLM:\SYSTEM\Setup\MoSetup" -Name "AllowUpgradesWithUnsupportedTPMOrCPU" -Value 1 -Type DWord -Force
                Set-ItemProperty -Path "HKLM:\SYSTEM\Setup\LabConfig" -Name "BypassTPMCheck" -Value 1 -Type DWord -Force
                Set-ItemProperty -Path "HKLM:\SYSTEM\Setup\LabConfig" -Name "BypassSecureBootCheck" -Value 1 -Type DWord -Force
                Set-ItemProperty -Path "HKLM:\SYSTEM\Setup\LabConfig" -Name "BypassRAMCheck" -Value 1 -Type DWord -Force
                Set-ItemProperty -Path "HKLM:\SYSTEM\Setup\LabConfig" -Name "BypassStorageCheck" -Value 1 -Type DWord -Force
                Set-ItemProperty -Path "HKLM:\SYSTEM\Setup\LabConfig" -Name "BypassCPUCheck" -Value 1 -Type DWord -Force

                Write-Host "`n--- Removing Apps ---" -ForegroundColor Green
                #Remove Copilot
                Get-AppxPackage -Name Microsoft.Copilot | Remove-AppxPackage
                    
                Write-Host "`n--- Stopping Services ---" -ForegroundColor Green
                # Windows Search Indexing
                Stop-Service -Name WSearch -Force
                Set-Service -Name WSearch -StartupType Disabled
                # Windows Telemetry
                Stop-Service -Name DiagTrack -Force
                Set-Service -Name DiagTrack -StartupType Disabled




