$ErrorActionPreference = "Stop"

# Check whether WinGet is available.
$winget = Get-Command winget.exe -ErrorAction SilentlyContinue

if (-not $winget) {
    Write-Host "WinGet isn't available. Trying to install it..."

    try {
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
        throw "Couldn't install WinGet automatically. Install or update App Installer, then reopen PowerShell and try again. Details: $_"
    }

    # WinGet may not appear in the current session immediately.
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) {
        throw "WinGet was installed but isn't available in this session. Reopen PowerShell and run the script again."
    }
}

# Install UniGetUI (formerly WingetUI).
Write-Host "Installing UniGetUI..."
& $winget.Source install --exact --id Devolutions.UniGetUI --source winget `
    --accept-package-agreements `
    --accept-source-agreements

if ($LASTEXITCODE -ne 0) {
    throw "UniGetUI installation failed (exit code $LASTEXITCODE)."
}

Write-Host "WinGet and UniGetUI are ready."
