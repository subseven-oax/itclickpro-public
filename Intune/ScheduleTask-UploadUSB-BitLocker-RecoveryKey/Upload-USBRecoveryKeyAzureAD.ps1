<#
.SYNOPSIS
    Backs up the BitLocker recovery key of a USB drive to Entra ID (Azure AD).
.DESCRIPTION
    Finds the drive letter of attached USB disks and runs BackupToAAD-BitLockerKeyProtector so the
    recovery key is stored on the device record. Assumes one BitLocker-protected USB drive and that its
    recovery password is the second key protector.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : Windows 10/11 x64 (also Windows VMs on Apple silicon Macs), per README
    Context : Scheduled task on BitLocker event 24660, runs as SYSTEM (deployed via Intune)
    Requires: Entra ID-joined device with internet access; BitLocker To Go enabled on the USB drive
    Credits : Drive detection adapted from a Stack Overflow answer (link in the code)
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/ScheduleTask-UploadUSB-BitLocker-RecoveryKey
#>

#Detect the Removable Drive letters
#Taken from https://stackoverflow.com/questions/10634396/get-the-drive-letter-of-usb-drive-in-powershell
# This script can be called by a schedule task deployed via Intune

$RemDrive = gwmi win32_diskdrive | ?{$_.interfacetype -eq "USB"} | %{gwmi -Query "ASSOCIATORS OF {Win32_DiskDrive.DeviceID=`"$($_.DeviceID.replace('\','\\'))`"} WHERE AssocClass = Win32_DiskDriveToDiskPartition"} | %{gwmi -Query "ASSOCIATORS OF {Win32_DiskPartition.DeviceID=`"$($_.DeviceID)`"} WHERE AssocClass = Win32_LogicalDiskToPartition"} | %{$_.deviceid}

#Store the recovery key to AzureAD with the device record
#Based on https://docs.microsoft.com/en-us/powershell/module/bitlocker/backup-bitlockerkeyprotector?view=windowsserver2019-ps

$BLV = Get-BitLockerVolume -MountPoint $RemDrive 
BackupToAAD-BitLockerKeyProtector -MountPoint $RemDrive -KeyProtectorId $BLV.KeyProtector[1].KeyProtectorId