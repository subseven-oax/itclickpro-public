<#
.SYNOPSIS
    Removes the 'Update All Chocolatey Packages' scheduled task.
.DESCRIPTION
    The task name must match the one in Register-ScheduledTask-UpdateChocolateyPackages.ps1.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : Windows 10/11 x64 (also Windows VMs on Apple silicon Macs), per README
    Context : Intune Win32 app uninstall command, runs as SYSTEM
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/ScheduleTask-UpgradeAllChocolateyPackages
#>

unregister-scheduledtask -taskname "Update All Chocolatey Packages" -confirm:$false