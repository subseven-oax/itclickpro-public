<#
.SYNOPSIS
    Sets the creation and last-write time of converted MP4 files from the date in their filename.
.DESCRIPTION
    Processes *_Converted*.mp4 files. Reads the date from 'yyyymmdd_hhmmss' or 'yyyy-mm-dd hh-mm-ss' at
    the start of the filename. Similar to UpdateMp4Timestamps.ps1, which sets only the creation time.
.PARAMETER FolderPath
    Folder containing the MP4 files to process.
.EXAMPLE
    .\Set-Video-Timestamps.ps1 -FolderPath "E:\Automatic Upload\Samsung SM-S938B\DCIM\Camera"
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run manually
    Exit    : Exits if the folder is not found
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/PowerShell/General
#>

Param(
    [Parameter(Mandatory=$true)]
    [string]$FolderPath
)

# Ensure folder exists
if (-not (Test-Path $FolderPath)) {
    Write-Error "Folder not found: $FolderPath"
    exit
}

# Pattern matches filenames beginning with either:
# 1) yyyyMMdd_HHmmss
# 2) yyyy-MM-dd HH-mm-ss
# Followed by optional text and ending with _Converted.mp4 (case-insensitive)
$regex = '^(?<date1>\d{8}_\d{6})|(?<date2>\d{4}-\d{2}-\d{2} \d{2}-\d{2}-\d{2})'

Get-ChildItem -Path $FolderPath -Filter "*_Converted*.mp4" | ForEach-Object {
    $file = $_
    $name = $file.Name

    # Try to extract either date format
    $match = [regex]::Match($name, $regex)

    if (-not $match.Success) {
        Write-Warning "Could not extract timestamp from file: $name"
        return
    }

    # Decide which format matched
    $timestampText = if ($match.Groups["date1"].Success) {
        $match.Groups["date1"].Value
    } elseif ($match.Groups["date2"].Success) {
        $match.Groups["date2"].Value
    }

    # Convert extracted text into a [datetime] object
    try {
        if ($timestampText -match '^\d{8}_\d{6}$') {
            # Format yyyyMMdd_HHmmss
            $dt = [datetime]::ParseExact($timestampText, "yyyyMMdd_HHmmss", $null)
        }
        elseif ($timestampText -match '^\d{4}-\d{2}-\d{2} \d{2}-\d{2}-\d{2}$') {
            # Format yyyy-MM-dd HH-mm-ss
            $dt = [datetime]::ParseExact($timestampText, "yyyy-MM-dd HH-mm-ss", $null)
        }
        else {
            throw "Unknown timestamp format in $timestampText"
        }
    }
    catch {
        Write-Warning "Failed to parse datetime for $name : $_"
        return
    }

    # Apply the times
    try {
        $file.CreationTime = $dt
        $file.LastWriteTime = $dt

        Write-Host "Updated: $name → $dt"
    }
    catch {
        Write-Warning "Failed to update timestamps for $name : $_"
    }
}