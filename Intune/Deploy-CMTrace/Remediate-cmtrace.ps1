<#
.SYNOPSIS
    Remediation: downloads CMTrace.exe into C:\Windows\System32.
.DESCRIPTION
    CMTrace is not redistributed here. Host the file yourself (OneDrive, SharePoint, GitHub, etc.) and
    set $FileURL, which is currently a placeholder.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (remediation script), run-as account: <confirm>
    Requires: Admin/SYSTEM rights, a download URL you control
    Exit    : No explicit exit code
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Deploy-CMTrace
#>

# Download CMTrace from your own shared Cloud File Storage (OneDrive, SharePoint, GoogleDrive, GitHub, etc.) and save it in C:\Windows\System32
$FileURL = "https://github.com/......."   # Make sure you change the URL
invoke-webrequest -uri $FileURL -outfile "C:\Windows\System32\cmtrace.exe"
