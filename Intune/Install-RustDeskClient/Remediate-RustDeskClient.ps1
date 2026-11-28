<#
.SYNOPSIS
    Remediation: installs or updates RustDesk, applies your server config and emails the ID and password.
.DESCRIPTION
    Downloads the latest release, installs it silently with the service, applies $rustdesk_cfg, sets a
    random 12-letter password and emails the ID and password to your IT team through Brevo SMTP.
.NOTES
    Author  : ItClick Pro (modified); original by the RustDesk team
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (remediation script), run-as account: <confirm>
    Requires: Fill in $rustdesk_cfg and the SMTP/email settings; admin/SYSTEM rights; internet access
    Exit    : No explicit exit codes
    Warning : SMTP credentials are stored in plain text in the script, and the RustDesk password is
              written to the script output and emailed.
    Credits : https://rustdesk.com/docs/en/self-host/client-deployment/
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Install-RustDeskClient
#>

$ErrorActionPreference= 'silentlycontinue'
################################## Please Fill Below This Line #########################################
# This script has been originally create by the RustDesk Team and modified by ItClick Pro
# The modifications are mainly to automate the installation and configuration of the RustDesk Client and email the ID and Password to the IT Support Team
# You can find the original script here: https://rustdesk.com/docs/en/self-host/client-deployment/

# Assign the value random password to the password variable
$rustdesk_pw=(-join ((65..90) + (97..122) | Get-Random -Count 12 | % {[char]$_}))
# If you prefer to use a fixed password, uncomment the line below and fill your password, then comment the line above
# $rustdesk_pw="yourpassword"

# Get your config string from your Web portal or from a pre-configured RustDesk client and Fill Below
$rustdesk_cfg="configstring"

################################## Please Do Not Edit Below This Line #########################################

# Run as administrator and stays in the current directory
if (-Not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))
{
    if ([int](Get-CimInstance -Class Win32_OperatingSystem | Select-Object -ExpandProperty BuildNumber) -ge 6000)
    {
        Start-Process PowerShell -Verb RunAs -ArgumentList "-NoProfile -ExecutionPolicy Bypass -Command `"cd '$pwd'; & '$PSCommandPath';`"";
        Exit;
    }
}

# This function will return the latest version and download link as an object
function getLatest()
{
    $Page = Invoke-WebRequest -Uri 'https://github.com/rustdesk/rustdesk/releases/latest' -UseBasicParsing
    $HTML = New-Object -Com "HTMLFile"
    try
    {
        $HTML.IHTMLDocument2_write($Page.Content)
    }
    catch
    {
        $src = [System.Text.Encoding]::Unicode.GetBytes($Page.Content)
        $HTML.write($src)
    }

    # Current example link: https://github.com/rustdesk/rustdesk/releases/download/1.2.6/rustdesk-1.2.6-x86_64.exe
    $Downloadlink = ($HTML.Links | Where {$_.href -match '(.)+\/rustdesk\/rustdesk\/releases\/download\/\d{1}.\d{1,2}.\d{1,2}(.{0,3})\/rustdesk(.)+x86_64.exe'} | select -first 1).href

    # bugfix - sometimes you need to replace "about:"
    $Downloadlink = $Downloadlink.Replace('about:', 'https://github.com')

    $Version = "unknown"
    if ($Downloadlink -match './rustdesk/rustdesk/releases/download/(?<content>.*)/rustdesk-(.)+x86_64.exe')
    {
        $Version = $matches['content']
    }

    if ($Version -eq "unknown" -or $Downloadlink -eq "")
    {
        Write-Output "ERROR: Version or download link not found."
        Exit
    }

    # Create object to return
    $params += @{Version = $Version}
    $params += @{Downloadlink = $Downloadlink}
    $Result = New-Object PSObject -Property $params

    return($Result)
}

$RustDeskOnGitHub = getLatest


$rdver = ((Get-ItemProperty  "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\RustDesk\").Version)

if ($rdver -eq $RustDeskOnGitHub.Version)
{
    Write-Output "RustDesk $rdver is the newest version."
    Exit
}

if (!(Test-Path C:\Temp))
{
    New-Item -ItemType Directory -Force -Path C:\Temp | Out-Null
}

cd C:\Temp

Invoke-WebRequest $RustDeskOnGitHub.Downloadlink -Outfile "rustdesk.exe"
Start-Process .\rustdesk.exe --silent-install
Start-Sleep -seconds 20

$ServiceName = 'Rustdesk'
$arrService = Get-Service -Name $ServiceName -ErrorAction SilentlyContinue

if ($arrService -eq $null)
{
    Write-Output "Installing service"
    cd $env:ProgramFiles\RustDesk
    Start-Process .\rustdesk.exe --install-service
    Start-Sleep -seconds 20
    $arrService = Get-Service -Name $ServiceName
}

while ($arrService.Status -ne 'Running')
{
    Start-Service $ServiceName
    Start-Sleep -seconds 5
    $arrService.Refresh()
}

cd $env:ProgramFiles\RustDesk\
.\rustdesk.exe --get-id | Write-Output -OutVariable rustdesk_id

.\rustdesk.exe --config $rustdesk_cfg

.\rustdesk.exe --password $rustdesk_pw

Write-Output "..............................................."
# Show the value of the ID Variable
Write-Output "RustDesk ID: $rustdesk_id"

# Show the value of the Password Variable
Write-Output "Password: $rustdesk_pw"
Write-Output "..............................................."

# Email the ID and Password to the IT Support Team, this assumes that you use a Brevo (Sendinblue) SMTP server
$smtpServer = "smtp-relay.brevo.com"
$smtpPort = 587
$smtpUser = "your_smtp_username"  # Fill your SMTP username
$smtpPass = "your_smtp_password"  # Fill your SMTP password
$from = "your_email@yourdomain.com"  # Fill the sender email address, to avoid being marked as spam, use an email address from your own domain and make sure it has been authorized to send emails using Brevo's SMTP relay
$to = "it-support@yourdomain.com"  # Fill the recipient email address
$subject = "New RustDesk Client Installed"
$body = "A new RustDesk client has been installed.`n`nID: $rustdesk_id`nPassword: $rustdesk_pw`n`nPlease add this client to your RustDesk management console."
$smtp = New-Object Net.Mail.SmtpClient($smtpServer, $smtpPort)
$smtp.EnableSsl = $true
$smtp.Credentials = New-Object System.Net.NetworkCredential($smtpUser, $smtpPass)
$msg = New-Object Net.Mail.MailMessage($from, $to, $subject, $body)
$smtp.Send($msg)
Write-Output "Email sent to IT Support Team."

# Clean up
Remove-Item C:\Temp\rustdesk.exe -Force