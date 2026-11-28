<#
.SYNOPSIS
    Registers a scheduled task that upgrades all Chocolatey packages monthly.
.DESCRIPTION
    Copies the unregister script to C:\Admin\ScheduledTasks\ChocoUpgradeAll and registers 'Update All
    Chocolatey Packages' from UpdateAllChocolateyPackages.xml (SYSTEM, third Thursday of the month at
    13:00, runs choco upgrade all -y).
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : Windows 10/11 x64 (also Windows VMs on Apple silicon Macs), per README
    Context : Intune Win32 app install command, runs as SYSTEM
    Requires: Chocolatey installed; the XML file in the same folder (the .intunewin package holds all
              files)
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/ScheduleTask-UpgradeAllChocolateyPackages
#>

$scriptdir = "c:\Admin\ScheduledTasks\ChocoUpgradeAll"
New-Item $scriptdir -ItemType Directory -Force
Copy-Item ".\Unregister-ScheduledTask-UpdateChocolateyPackages.ps1" -Destination $scriptdir -Force
Register-ScheduledTask -xml (Get-Content '.\UpdateAllChocolateyPackages.xml' | Out-String) -TaskName "Update All Chocolatey Packages" -Force