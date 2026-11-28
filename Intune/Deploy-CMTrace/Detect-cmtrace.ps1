<#
.SYNOPSIS
    Detection: is CMTrace.exe present in C:\Windows\System32?
.DESCRIPTION
    Pairs with Remediate-cmtrace.ps1.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (detection script), run-as account: <confirm>
    Exit    : 0 = present (compliant), 1 = missing or error
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Deploy-CMTrace
#>

# Define path for CMTrace
$FilePath = "c:\windows\system32\cmtrace.exe"

# Test if CMTrace.exe exists
Try {
    $check = Test-Path -Path $FilePath -ErrorAction Stop
    If ($check -eq $true){
        Write-Output "Compliant"
        Exit 0
    } 
    Write-Warning "Not Compliant"
    Exit 1
} 
Catch {
    Write-Warning "Not Compliant"
    Exit 1
}