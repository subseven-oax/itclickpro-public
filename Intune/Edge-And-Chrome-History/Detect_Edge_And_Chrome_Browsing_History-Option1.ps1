<#
.SYNOPSIS
    Detection (Option 1): is the browsing-history CSV missing or older than 1 day?
.DESCRIPTION
    Exits 1 when C:\Admin\chrome_history.csv does not exist or is older than the threshold (1 day),
    which triggers the remediation. Change the number of days to collect less often.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Intune remediation (detection), run with the logged-on credentials (per README)
    Exit    : 0 = CSV recent, 1 = CSV missing or old
    Privacy : Collects users' browsing data. Tell users and check your policy and legal requirements
              first.
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Edge-And-Chrome-History
#>

# Define the file path
$filePath = "C:\\Admin\\chrome_history.csv"

# Check if the file exists
if (Test-Path $filePath) {
    # Get the file's last write time
    $lastWriteTime = (Get-Item $filePath).LastWriteTime

    # Calculate the time difference
    $timeDifference = (Get-Date) - $lastWriteTime

    # Check if the file is older than 1 day
    if ($timeDifference.Days -ge 1) {   #  You can change the number of days so the collection of history isn't done every day
        Write-Output "The file is older than 1 day."
        Exit 1
    } else {
        Write-Output "The file is not older than 1 day."
        Exit 0
    }
} else {
    Write-Output "The file does not exist."
    Exit 1
}