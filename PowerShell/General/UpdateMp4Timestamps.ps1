<#
.SYNOPSIS
    Sets the creation time of MP4 files from timestamps in their filenames.
.DESCRIPTION
    Scans a folder for *_Converted.mp4, reads 'yyyymmdd_hhmmss' or 'yyyy-mm-dd hh-mm-ss' from the
    filename and applies it to CreationTime. Similar to Set-Video-Timestamps.ps1.
.PARAMETER FolderPath
    Full path of the folder containing the MP4 files.
.EXAMPLE
    .\UpdateMp4Timestamps.ps1 -FolderPath "C:\Users\Name\Videos\Converted"
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run manually
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/PowerShell/General
#>

param (
    [Parameter(Mandatory=$true, HelpMessage="Enter the path to the folder containing your MP4 files.")]
    [string]$FolderPath
)

# Get all MP4 files ending in _Converted.mp4
$files = Get-ChildItem -Path $FolderPath -Filter "*_Converted.mp4" -File

foreach ($file in $files) {
    $foundDate = $null
    $fileName = $file.BaseName 

    # Pattern 1: yyyymmdd_hhmmss (e.g., 20231025_143005)
    if ($fileName -match '(\d{8})_(\d{6})') {
        $dateStr = $Matches[1]
        $timeStr = $Matches[2]
        $format = "yyyyMMdd_HHmmss"
        $foundDate = [datetime]::ParseExact("$dateStr`_$timeStr", $format, $null)
    }
    # Pattern 2: yyyy-mm-dd hh-mm-ss (e.g., 2023-10-25 14-30-05)
    elseif ($fileName -match '(\d{4}-\d{2}-\d{2})\s(\d{2}-\d{2}-\d{2})') {
        $datePart = $Matches[1]
        $timePart = $Matches[2]
        $format = "yyyy-MM-dd HH-mm-ss"
        $foundDate = [datetime]::ParseExact("$datePart $timePart", $format, $null)
    }

    if ($foundDate) {
        Write-Host "Updating $($file.Name) to $foundDate" -ForegroundColor Cyan
        $file.CreationTime = $foundDate
    } else {
        Write-Warning "Could not parse date from filename: $($file.Name)"
    }
}
