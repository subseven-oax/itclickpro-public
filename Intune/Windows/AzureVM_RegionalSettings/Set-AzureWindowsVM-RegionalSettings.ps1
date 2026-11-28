<#
.SYNOPSIS
    Sets regional settings to English (UK) on an Azure Windows VM, then restarts it.
.DESCRIPTION
    Downloads an exported regional-settings XML (in this repo), applies it with intl.cpl, then sets
    system locale, user language, culture, home location (GeoId 242) and time zone (GMT Standard Time).
    To export your own: get-culture | select * | export-clixml <PATH>\Regional.xml
.NOTES
    Author  : Victor Valentin
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run on the Azure VM (custom script extension or similar): <confirm>
    Requires: An exported regional-settings XML reachable by URL; admin rights; a D: drive (temporary
              file)
    Warning : Restarts the VM after 40 seconds.
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Windows/AzureVM_RegionalSettings
#>

# Downdload XML file
$XMLfileURL = "https://github.com/subseven-oax/itclickpro-public/raw/main/Intune/Windows/AzureVM_RegionalSettings/AzureVM-GB-RegionalSettings.xml"  # Replace URL with the one for your XML file
$XMLfile = "D:\AzureVM-GB-XMLfile.xml"   # Set the temporal location of the XML file in the Virtual Machine, most Windows Azure VMs have a D: drive
$webclient = New-Object System.Net.WebClient
$webclient.DownloadFile($XMLfileURL,$XMLfile)


# Set regional settings using XML file
& $env:SystemRoot\System32\control.exe "intl.cpl,,/f:`"$XMLfile`""

# Set languages
Set-WinSystemLocale en-GB     # For Language Code IDentifiers (LCID) see https://learn.microsoft.com/en-us/openspecs/windows_protocols/ms-lcid/70feba9f-294e-491e-b6eb-56532684c37f 
Set-WinUserLanguageList -LanguageList en-GB -Force
Set-Culture -CultureInfo en-GB
Set-WinHomeLocation -GeoId 242     # Change value according to your needs, for other regions check https://learn.microsoft.com/en-gb/windows/win32/intl/table-of-geographical-locations?redirectedfrom=MSDN 
Set-TimeZone -Name "GMT Standard Time"   # run "Get-TimeZone -ListAvailable | Format-Table" to get a list of the different Time Zones to choose the one you need

# restart virtual machine to apply regional settings
Start-sleep -Seconds 40
Restart-Computer
