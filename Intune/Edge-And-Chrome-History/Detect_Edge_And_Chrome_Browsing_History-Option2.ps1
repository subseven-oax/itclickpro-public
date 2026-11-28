<#
.SYNOPSIS
    Detection (Option 2): do Chrome or Edge history files exist for the current user?
.DESCRIPTION
    Exits 1 when the Chrome (or else the Edge) History file is found, which triggers the remediation.
    There is no age check, so the remediation can run on every evaluation.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (detection), run with the logged-on credentials (per README)
    Exit    : 0 = neither file exists, 1 = a history file exists
    Privacy : Collects users' browsing data. Tell users and check your policy and legal requirements
              first.
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Edge-And-Chrome-History
#>

# Define the file path

$filePath = "$Env:SystemDrive\Users\$Env:USERNAME\AppData\Local\Google\Chrome\User Data\Default\History" # Path to Chrome "History" file
# Check if Chrome history file exists
if (Test-Path $filePath) {
    Write-Output "Chrome history file exists."
    Exit 1
} else {
    $filePath = "$Env:systemdrive\Users\$UserName\AppData\Local\Microsoft\Edge\User Data\Default\History"  # Path to Edge "History" file
    # Check if Edge history file exists
    if (Test-Path $filePath) {
        Write-Output "Edge history file exists."
        Exit 1
    } else {
        Write-Output "Neither Chrome or Edge history files exist"
        Exit 0
    }
}