REM ==============================================================================
REM Fix-WindowsUpdates.bat
REM   Resets Windows Update by renaming the SoftwareDistribution and catroot2 folders.
REM
REM Stops wuauserv, bits and cryptsvc, renames both folders to .old (not deleted), restarts the services
REM and triggers an update detection.
REM
REM Author  : Victor Valentin
REM Updated : Unknown
REM Tested  : Yes, on multiple devices. A fix is not guaranteed: whether it resolves the issue depends on its underlying cause.
REM Context : Run manually
REM Requires: Run as administrator
REM Link    : https://github.com/subseven-oax/itclickpro-public/tree/main/Batch%20-%20Windows/IT%20Support
REM ==============================================================================

REM Fix Windows Update by renaming the SoftwareDistribution and catroot2 folders
REM This will force Windows Update to create new folders and download updates again, which can fix issues with Windows Update not working properly
REM Note that this will not delete the old folders, so if you need to restore them, you can just rename them back
REM This script should be run as an administrator, otherwise it will not have the necessary permissions to stop services and rename folders

REM Stop services
net stop wuauserv
net stop bits
net stop cryptsvc

REM Rename the folder where updates are stored

ren %Systemroot%\SoftwareDistribution SoftwareDistribution.old
ren %Systemroot%\System32\catroot2 catroot2.old

REM Restart services
net start wuauserv
net start bits
net start cryptsvc

REM Check for updates
wuauclt /detectnow
echo Windows Update has been reset. Please check for updates again.
