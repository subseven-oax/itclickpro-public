<#
.SYNOPSIS
    Creates a local administrator account if it does not already exist.
.DESCRIPTION
    Creates the account named in $accountName with the password in $password (never expires) and adds it
    to the Administrators group. Pairs with the Detect-/Remediate-local-admin-password-expiry scripts.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune platform script, run-as SYSTEM: <confirm>
    Requires: Admin/SYSTEM rights
    Warning : $password is a placeholder. A fixed password in a script is readable by anyone with the
              script: use a random password or Windows LAPS.
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Create-Local-admin-plus-remediation
#>

# Define the account name and password
$accountName = "NewAdmin"
$password = "P@ssw0rd!"

# Check if the account exists
$account = Get-LocalUser -Name $accountName -ErrorAction SilentlyContinue

if ($account) {
    # Account exists
    Write-Output "The already exists."
} else {
    # Account does not exist, create a new local administrator account
    $securePassword = ConvertTo-SecureString $password -AsPlainText -Force
    New-LocalUser -Name $accountName -Password $securePassword -PasswordNeverExpires -AccountNeverExpires -FullName "Local Administrator" -Description "Local Administrator Account"
    Add-LocalGroupMember -Group "Administrators" -Member $accountName
    Write-Output "Account '$accountName' created and added to the Administrators group."
}