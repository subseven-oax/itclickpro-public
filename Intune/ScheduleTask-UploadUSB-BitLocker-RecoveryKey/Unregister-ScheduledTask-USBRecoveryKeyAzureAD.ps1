<#
.SYNOPSIS
    Removes the 'Upload USB Recovery Key to AzureAD' scheduled task.
.DESCRIPTION
    The task name must match the one in Register-ScheduledTask-USBRecoveryKeyAzureAD.ps1.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : Windows 10/11 x64 (also Windows VMs on Apple silicon Macs), per README
    Context : Intune Win32 app uninstall command, runs as SYSTEM
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/ScheduleTask-UploadUSB-BitLocker-RecoveryKey
#>

# Delete scheduled task, note that the task name must match the name given in Register-ScheduledTask-USBRecoveryKeyAzureAD.ps1
unregister-scheduledtask -taskname "Upload USB Recovery Key to AzureAD" -confirm:$false