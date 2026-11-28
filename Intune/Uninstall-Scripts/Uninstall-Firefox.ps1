<#
.SYNOPSIS
    Uninstalls Mozilla Firefox (x64) silently using its helper.exe.
.DESCRIPTION
    Runs C:\Program Files\Mozilla Firefox\uninstall\helper.exe /s when the file exists.
.NOTES
    Author  : Victor Valentin
    Updated : <yyyy-mm-dd>
    Tested  : Windows x64 with Firefox x64, versions 98.0.1 to 125.0.3
    Context : Deployed via Intune; run-as: <confirm>
    Exit    : $LASTEXITCODE (reporting only)
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Uninstall-Scripts
#>

# Full path of uninstall executable file file
$file = 'C:\Program Files\Mozilla Firefox\uninstall\helper.exe'

# Check if helper.exe exists, tested on versions from 98.0.1 to 125.0.3
if  (Test-Path -Path $file -PathType Leaf) {
    try {
        # If helper.exe exists, runs the uninstallation process
        Start-Process $file -Wait -ArgumentList "/s" -Verb RunAs -WindowStyle Hidden
        }
    catch {
        throw $_.Exception.Message
        }
}

exit $LASTEXITCODE    # Returns the value 0 if succeded, and 1 if failed - For reporting purposes only