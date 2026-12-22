# Packs a directory into a ZIP with "/" as the path separator.
#
# Compress-Archive in Windows PowerShell 5.1 writes "\", which unzip on Linux
# treats as part of the file name, so the theme arrives without its folders.

param(
    [Parameter(Mandatory = $true)][string]$SourceDir,
    [Parameter(Mandatory = $true)][string]$DestinationZip
)

$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$source = (Resolve-Path -LiteralPath $SourceDir).Path.TrimEnd('\')
$rootName = Split-Path -Leaf $source

if (Test-Path -LiteralPath $DestinationZip) {
    Remove-Item -LiteralPath $DestinationZip -Force
}

$archive = [System.IO.Compression.ZipFile]::Open($DestinationZip, 'Create')
try {
    $files = Get-ChildItem -LiteralPath $source -Recurse -File -Force
    foreach ($file in $files) {
        # Relative to the parent, so the archive holds one top-level folder.
        $relative = $file.FullName.Substring($source.Length).TrimStart('\')
        $entryName = "$rootName/" + ($relative -replace '\\', '/')
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $file.FullName, $entryName, 'Optimal') | Out-Null
    }
    Write-Output "Packed files: $($files.Count)"
}
finally {
    $archive.Dispose()
}
