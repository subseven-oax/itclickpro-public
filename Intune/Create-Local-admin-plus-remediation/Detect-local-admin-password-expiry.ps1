<#
.SYNOPSIS
    Detection: reports whether a local account exists.
.DESCRIPTION
    Exits 1 (remediation runs) when the account exists and 0 when it does not. It does not inspect the
    password-expiry settings. $accountName is a placeholder (ExistingUser).
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (detection script), run-as account: <confirm>
    Exit    : 0 = account not found, 1 = account found
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Create-Local-admin-plus-remediation
#>

# Define the account name and password
$accountName = "ExistingUser"

# Check if the account exists
$account = Get-LocalUser -Name $accountName -ErrorAction SilentlyContinue

if ($account) {
        Write-Output "The account '$accountName' exists."
        Exit 1
} else {
    # Account does not exist
    Write-Output "The account '$accountName' doesn't exist."
    Exit 0
}