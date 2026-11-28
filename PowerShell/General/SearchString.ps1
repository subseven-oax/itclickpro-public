<#
.SYNOPSIS
    Finds files that contain a string, as plain text or as hex-encoded UTF-8 bytes.
.DESCRIPTION
    Prints the path of each file with a match.
.PARAMETER SearchRoot
    Folder to search recursively (default: current folder).
.PARAMETER SearchString
    String to find (default: target).
.EXAMPLE
    .\SearchString.ps1 -SearchRoot "C:\Temp" -SearchString "apikey"
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run manually
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/PowerShell/General
#>

param (
    [string]$SearchRoot = ".",
    [string]$SearchString = "target"
)

# Convert the search string to its hexadecimal representation
function ConvertTo-Hex {
    param ([string]$Text)
    return ($Text.ToCharArray() | ForEach-Object { [System.Text.Encoding]::UTF8.GetBytes($_) } | ForEach-Object { $_.ToString("X2") }) -join ""
}

$HexString = ConvertTo-Hex -Text $SearchString

# Search through files
Get-ChildItem -Path $SearchRoot -Recurse -File | ForEach-Object {
    $FilePath = $_.FullName
    try {
        $Content = Get-Content -Path $FilePath -Raw -ErrorAction Stop

        $FoundPlain = $Content -match [regex]::Escape($SearchString)

        $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Content)
        $HexContent = ($Bytes | ForEach-Object { $_.ToString("X2") }) -join ""
        $FoundHex = $HexContent -match $HexString

        if ($FoundPlain -or $FoundHex) {
            Write-Output $FilePath
        }
    } catch {
        Write-Warning "Could not read file: $FilePath"
    }
}