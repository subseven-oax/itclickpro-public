<#
.SYNOPSIS
    Remediation: installs or upgrades Foxit Reader to the latest version.
.DESCRIPTION
    Gets the latest English MSI with the Evergreen module and installs it silently (/quiet /norestart).
    Installs the Evergreen module (AllUsers). Evergreen supports other apps: run Get-EvergreenEndpoint.
.NOTES
    Author  : Victor Valentin
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (remediation script), run-as account: <confirm>
    Requires: Windows 10/11 x64 or ARM64 (x86 not supported); PowerShell Gallery access; admin/SYSTEM
              rights
    Exit    : No explicit exit code
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/UpgradeFoxitReaderRemedation
#>

# Function to get the installed version of FoxitReader using WMI
function Get-FoxitReaderVersion {
    try {
        $FoxitReaderApp = Get-WmiObject -Class Win32_Product | Where-Object { $_.Name -like "FoxitReader*" }
        if ($FoxitReaderApp) {
            return $FoxitReaderApp.Version
        }
    } catch {
        Write-Output "An error occurred while retrieving the FoxitReader version."
        return $null
    }
    return $null
}

# Function to check if a PowerShell module is installed
function Test-ModuleInstalled {
    param (
        [string]$moduleName
    )
    $module = Get-Module -ListAvailable -Name $moduleName
    return $null -ne $module
}

# Function to install a PowerShell module
function Install-ModuleIfNotInstalled {
    param (
        [string]$moduleName
    )
    if (-not (Test-ModuleInstalled -moduleName $moduleName)) {
        Write-Output "Module '$moduleName' is not installed. Installing..."
        Install-Module -Name $moduleName -Force -Scope AllUsers
    } else {
        Write-Output "Module '$moduleName' is already installed."
    }
}

# Function to download and install FoxitReader
function Install-FoxitReader {
    $installerPath = "$env:TEMP\FoxitReaderInstallerFull.msi"
    Invoke-WebRequest -Uri $FoxitReaderDownloadUrl -OutFile $installerPath
    Start-Process msiexec.exe -ArgumentList "/i `"$installerPath`" /quiet /norestart" -Wait
    Remove-Item $installerPath
}

# Check and install the Evergreen module if not installed
Install-ModuleIfNotInstalled -moduleName "Evergreen"
Import-Module Evergreen

# Get URL for the latetest version of FoxitReader available online
$FoxitReaderAppOnline = Invoke-EvergreenApp -Name FoxitReader| Where-Object {$_.Language -eq 'English'}
$FoxitReaderDownloadUrl = $FoxitReaderAppOnline.URI

# Get the installed version of FoxitReader
$installedVersion = Get-FoxitReaderVersion
if ($installedVersion) {
    Write-Output "FoxitReader is installed. Version: $installedVersion"
    $FoxitReaderInst = [Version]$installedVersion
    $FoxitReaderLatest = [Version]$FoxitReaderAppOnline.Version
    if ($FoxitReaderLatest -gt $FoxitReaderInst) {
        Write-Output "Upgrading to the latest version..."
        Install-FoxitReader
    }
} else {
    Write-Output "FoxitReader is not installed. Installing the latest version..."
    Install-FoxitReader
}

Write-Output "FoxitReader installation or upgrade completed."