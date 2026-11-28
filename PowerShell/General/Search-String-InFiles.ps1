<#
.SYNOPSIS
    Searches files recursively for one or more strings and lists path, line number and string found.
.DESCRIPTION
    Edit $searchWords (strings to find) and the path in Get-ChildItem (currently C:\Full_path\). Use
    -Include to limit the file types.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run manually
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/PowerShell/General
#>

$searchWords = @('string-1','string-2','string-x')

Foreach ($sw in $searchWords)
{
    # You can also use the -include parameter to only search in specific type of files, see example below: 
    # Example:  Get-Childitem -Path "C:\Full_path\" -Recurse -include "*.txt","*.xml","*.properties" | 

    Get-Childitem -Path "C:\Full_path\" -Recurse -include "*.*" | 
    Select-String -Pattern "$sw" | 
    Select Path,LineNumber,@{n='SearchWord';e={$sw}}
}