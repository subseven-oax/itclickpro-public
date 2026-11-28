<#
.SYNOPSIS
    Registers a scheduled task that uploads USB BitLocker recovery keys to Entra ID (Azure AD).
.DESCRIPTION
    Copies the upload and unregister scripts to C:\Admin\ScheduledTasks\USBRecoveryKeyAzureAD and
    registers 'Upload USB Recovery Key to AzureAD' from Upload-USBRecoveryKeyAzureAD.xml. The task runs
    as SYSTEM when BitLocker event 24660 (USB encryption started) is logged.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : Windows 10/11 x64 (also Windows VMs on Apple silicon Macs), per README
    Context : Intune Win32 app install command, runs as SYSTEM
    Requires: Intune-enrolled Windows 10 20H2+ or 11 (64-bit); the XML file in the same folder
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/ScheduleTask-UploadUSB-BitLocker-RecoveryKey
#>

# A schedule task is first manually created and tested on a device, the scheduled task is then exported to XML to be able to deploy it via MS Intune
# Define where the uninstall script, and script to upload BitLocker key will be stored
$scriptdir = "C:\Admin\ScheduledTasks\USBRecoveryKeyAzureAD"

# Force creation of folder
New-Item $scriptdir -ItemType Directory -Force

# Copy files to local folder
Copy-Item ".\Unregister-ScheduledTask-USBRecoveryKeyAzureAD.ps1" -Destination $scriptdir -Force
Copy-Item ".\Upload-USBRecoveryKeyAzureAD.ps1" -Destination $scriptdir -Force

# Create new schedule task, modify "Upload-USBRecoveryKeyAzureAD.xml" to reflect the name of your XML file, the XML file in this repo has been created on a Windows 11 machine but it also works on Windows 10
Register-ScheduledTask -xml (Get-Content '.\Upload-USBRecoveryKeyAzureAD.xml' | Out-String) -TaskName "Upload USB Recovery Key to AzureAD" -Force