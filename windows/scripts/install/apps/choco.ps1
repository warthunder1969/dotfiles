$ErrorActionPreference = "Stop"

# Chocolatey requires an elevated PowerShell session.
$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)

if (-not $principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    throw "Close PowerShell, reopen it as Administrator, and run this script again."
}

# Install Chocolatey if it's not already installed.
$choco = Get-Command choco.exe -ErrorAction SilentlyContinue

if (-not $choco) {
    Write-Host "Installing Chocolatey..."

    [Net.ServicePointManager]::SecurityProtocol = `
        [Net.ServicePointManager]::SecurityProtocol -bor 3072

    Set-ExecutionPolicy Bypass -Scope Process -Force

    Invoke-Expression (
        (New-Object Net.WebClient).DownloadString(
            "https://community.chocolatey.org/install.ps1"
        )
    )

    # Make Chocolatey available in this PowerShell session.
    $env:Path = "$env:ALLUSERSPROFILE\chocolatey\bin;$env:Path"
    $choco = Get-Command choco.exe -ErrorAction SilentlyContinue
}

if (-not $choco) {
    throw "Chocolatey wasn't found after installation. Reopen PowerShell and try again."
}

# Install Chocolatey GUI.
Write-Host "Installing Chocolatey GUI..."
& $choco.Source install chocolateygui --yes

if ($LASTEXITCODE -ne 0) {
    throw "Chocolatey GUI installation failed (exit code $LASTEXITCODE)."
}

Write-Host "Chocolatey and Chocolatey GUI are installed."
