<#
.SYNOPSIS
    Uninstalls the Sophos Endpoint Agent.
.DESCRIPTION
    Runs SophosUninstall.exe --quiet (Core Agent 2022.4 and later) and uninstallgui.exe --quiet (2022.2
    and older) when present.
.NOTES
    Author  : Victor Valentin
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Deployed via Intune; run-as: <confirm>
    Requires: Tamper Protection disabled on the device
    Exit    : $LASTEXITCODE (reporting only)
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Uninstall-Scripts
#>

# Full path of executable file file
$file = 'C:\Program Files\Sophos\Sophos Endpoint Agent\SophosUninstall.exe'
$file2 = 'C:\Program Files\Sophos\Sophos Endpoint Agent\uninstallgui.exe'

# Check if SophosUninstall.exe exists, this is for Core Agent 2022.4 and later
if  (Test-Path -Path $file -PathType Leaf) {
    try {
        # Sophos Agent uninstallation only happens if the SophosUninstall.exe file exists
        Start-Process $file -Wait -ArgumentList "--quiet" -Verb RunAs -WindowStyle Hidden
        }
    catch {
        throw $_.Exception.Message
        }
}

# Check if uninstallgui.exe exists, this is for Core Agent 2022.2 and older
if  (Test-Path -Path $file2 -PathType Leaf) {
    try {
        # Sophos Agent uninstallation only happens if the SophosUninstall.exe file exists
        Start-Process $file2 -Wait -ArgumentList "--quiet" -Verb RunAs -WindowStyle Hidden
        }
    catch {
        throw $_.Exception.Message
        }
}
exit $LASTEXITCODE    # Returns the value 0 if succeded, and 1 if failed - For reporting purposes only