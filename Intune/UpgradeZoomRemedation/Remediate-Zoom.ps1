<#
.SYNOPSIS
    Remediation: installs or upgrades Zoom to the latest version.
.DESCRIPTION
    Gets the latest MSI (x64 or ARM64) with the Evergreen module and installs it silently with Zoom
    options (no Google/Facebook sign-in, keep signed in, audio auto-adjust). Installs the Evergreen
    module (AllUsers). Evergreen supports other apps: run Get-EvergreenEndpoint.
.NOTES
    Author  : Victor Valentin
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (remediation script), run-as account: <confirm>
    Requires: Windows 10/11 x64 or ARM64 (x86 not supported); PowerShell Gallery access; admin/SYSTEM
              rights
    Exit    : No explicit exit code
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/UpgradeZoomRemedation
#>

# Function to get the installed version of Zoom using WMI
function Get-ZoomVersion {
    try {
        $zoomApp = Get-WmiObject -Class Win32_Product | Where-Object { $_.Name -like "Zoom*" }
        if ($zoomApp) {
            return $zoomApp.Version
        }
    } catch {
        Write-Output "An error occurred while retrieving the Zoom version."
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

# Function to download and install Zoom
function Install-Zoom {
    $installerPath = "$env:TEMP\ZoomInstallerFull.msi"
    Invoke-WebRequest -Uri $zoomDownloadUrl -OutFile $installerPath
    Start-Process msiexec.exe -ArgumentList "/i `"$installerPath`" /quiet /norestart MSIRESTARTMANAGERCONTROL=`"Disable`" ZConfig=`"nogoogle=1`" ZConfig=`"nofacebook=1`" ZRecommend=`"KeepSignedIn=1`" ZRecommend=`"AudioAutoAdjust=1`"" -Wait
    Remove-Item $installerPath
}

# Check and install the Evergreen module if not installed
Install-ModuleIfNotInstalled -moduleName "Evergreen"
Import-Module Evergreen

# Detect the system architecture, get URL and version of zoom available online
$architecture = $Env:PROCESSOR_ARCHITECTURE
if ($architecture -eq "ARM64") {
    $zoomAppOnline = Invoke-EvergreenApp -Name Zoom| Where-Object {$_.Type -eq 'msi' -and ($_.Platform -eq 'Desktop') -and ($_.Architecture -eq 'ARM64')}
} else {
    $zoomAppOnline = Invoke-EvergreenApp -Name Zoom| Where-Object {$_.Type -eq 'msi' -and ($_.Platform -eq 'Desktop') -and ($_.Architecture -eq 'x64')}
}
$zoomDownloadUrl = $zoomAppOnline.URI

# Get the installed version of Zoom
$installedVersion = Get-ZoomVersion
if ($installedVersion) {
    Write-Output "Zoom is installed. Version: $installedVersion"
    $zoomInst = [Version]$installedVersion
    $zoomLatest = [Version]$zoomAppOnline.Version
    if ($zoomLatest -gt $zoomInst) {
        Write-Output "Upgrading to the latest version..."
        Install-Zoom
    }
} else {
    Write-Output "Zoom is not installed. Installing the latest version..."
    Install-Zoom
}

Write-Output "Zoom installation or upgrade completed."