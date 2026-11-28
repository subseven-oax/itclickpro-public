<#
.SYNOPSIS
    Installs Chocolatey (if missing) and a list of packages.
.DESCRIPTION
    Edit $ChocoPackages (example: adobereader, googlechrome, python3). Can run directly on a device or
    be deployed with Intune.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : Intune (per script comment)
    Context : Intune platform script, or run directly
    Requires: Admin/SYSTEM rights, internet access
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Install-ChocolateyPackages
#>

# This script can be run directly on a device or deployed with tools such as Intune (successfuly tested in Intune) 

# Define list of chocolatey packages to install, search packages names here https://community.chocolatey.org/packages
$ChocoPackages = @("adobereader","googlechrome","python3")
$ChocoInstall = Join-Path ([System.Environment]::GetFolderPath("CommonApplicationData")) "Chocolatey\bin\choco.exe"

# Install chocolatey if not installed
if(!(Test-Path $ChocoInstall)) {
	try {
		Invoke-Expression ((New-Object net.webclient).DownloadString('https://community.chocolatey.org/install.ps1')) -ErrorAction Stop
	}
	catch {
		Throw "Failed to install Chocolatey"
	}
}

# Install all chocolatey packages
Foreach($Package in $ChocoPackages) {
	try {
		Invoke-Expression "cmd.exe /c $ChocoInstall Install $Package -y" -ErrorAction Stop
	}
	catch {
		Throw "Failed to install $Package"
	}
}