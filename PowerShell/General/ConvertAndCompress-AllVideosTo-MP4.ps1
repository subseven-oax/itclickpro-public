<#
.SYNOPSIS
    Converts and compresses MOV and MP4 videos to MP4 with FFmpeg.
.DESCRIPTION
    Skips files already named *_converted, writes the result next to the source and moves the original
    to the archive folder after a successful conversion.
.PARAMETER SourceFolder
    Folder with the source video files.
.PARAMETER ArchiveFolder
    Folder where originals are moved after a successful conversion (created if missing).
.PARAMETER VideoCodec
    Optional. Video codec (default: libx264).
.PARAMETER Pixel_Format
    Optional. Pixel format (default: yuv420p).
.EXAMPLE
    .\ConvertAndCompress-AllVideosTo-MP4.ps1 -SourceFolder "C:\Videos" -ArchiveFolder "C:\Archive"
.EXAMPLE
    .\ConvertAndCompress-AllVideosTo-MP4.ps1 -SourceFolder "C:\Videos" -ArchiveFolder "C:\Archive" -VideoCodec h264_nvenc
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run manually
    Requires: FFmpeg on the PATH
    Exit    : 1 = source folder not found, 0 = nothing to convert or finished
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/PowerShell/General
#>

param(
    [Parameter(Mandatory=$true)]
    [string]$SourceFolder,
    
    [Parameter(Mandatory=$true)]
    [string]$ArchiveFolder,
    
    [string]$VideoCodec = "libx264",
    [string]$Pixel_Format = "yuv420p"
)

# Validate source folder exists
if (-not (Test-Path $SourceFolder)) {
    Write-Error "Source folder not found: $SourceFolder"
    exit 1
}

# Create archive folder if it doesn't exist
if (-not (Test-Path $ArchiveFolder)) {
    Write-Host "Creating archive folder: $ArchiveFolder"
    New-Item -ItemType Directory -Path $ArchiveFolder -Force | Out-Null
}

# Get all MOV and MP4 files that don't end with "_converted"
$files = @(
    Get-ChildItem -Path $SourceFolder -Filter "*.MOV" -File
    Get-ChildItem -Path $SourceFolder -Filter "*.MP4" -File
) | Where-Object { $_.BaseName -notmatch "_converted$" }

if ($files.Count -eq 0) {
    Write-Host "No files to convert found in $SourceFolder"
    exit 0
}

Write-Host "Found $($files.Count) file(s) to process"

foreach ($file in $files) {
    $outputFileName = "$($file.BaseName)_converted$($file.Extension)"
    $outputPath = Join-Path $SourceFolder $outputFileName
    
    Write-Host "Converting: $($file.Name) -> $outputFileName"
    
    # Run FFmpeg conversion
    & ffmpeg -i "$($file.FullName)" -c:v $VideoCodec -pix_fmt $Pixel_Format -y "$outputPath"
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Successfully converted: $($file.Name)"
        
        # Move original file to archive folder
        Move-Item -Path $file.FullName -Destination (Join-Path $ArchiveFolder $file.Name) -Force
        Write-Host "Archived original: $($file.Name)"
    }
    else {
        Write-Error "Failed to convert: $($file.Name)"
    }
}

Write-Host "Conversion process completed"