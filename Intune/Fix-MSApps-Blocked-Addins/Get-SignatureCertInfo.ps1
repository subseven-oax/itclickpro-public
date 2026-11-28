<#
.SYNOPSIS
    Outputs the signing certificate (Base64) and thumbprint of a DLL.
.DESCRIPTION
    Reads the Authenticode signature of the file in $DllFile (the Adobe PDFMaker add-in in the example)
    and prints the signer certificate in Base64 and its thumbprint. Folder: Fix-MSApps-Blocked-Addins.
.NOTES
    Author  : <confirm>
    Updated : <yyyy-mm-dd>
    Tested  : <confirm>
    Context : Run manually
    Requires: Read access to the DLL
.LINK
    https://github.com/subseven-oax/itclickpro-public/tree/main/Intune/Fix-MSApps-Blocked-Addins
#>

# Define Add-in DLL file path
$DllFile = "C:\Program Files\Adobe\Acrobat DC\PDFMaker\Common\PDFMakerAPI.dll"
# Get signature from Add-in DLL file
$FileSignature = Get-AuthenticodeSignature -FilePath $DllFile
# Get certificate from signature
$FileCertificate = $FileSignature.SignerCertificate
# Export certificate to Base64 format
$B64Cert = [System.Convert]::ToBase64String(([System.Security.Cryptography.X509Certificates.X509Certificate2]::new($FileCertificate)).Export('Cert'))
Write-Output $B64Cert
# Get the certificate Thumbprint
Write-Output $FileCertificate.thumbprint