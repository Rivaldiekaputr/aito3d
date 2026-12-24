# Fix SolidWorks 2024 TypeLib & Setup registry paths pointing to missing "SOLIDWORKS (2)"
# Run in PowerShell as Administrator!

$ErrorActionPreference = "Stop"
$old = "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS (2)"
$new = "C:\Program Files\SOLIDWORKS Corp\SOLIDWORKS"

if (-not (Test-Path "$new\sldworks.tlb")) {
    throw "Target $new\sldworks.tlb not found!"
}

$fixed = 0
Get-ChildItem "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Classes\TypeLib" -Recurse -ErrorAction SilentlyContinue | ForEach-Object {
    $prop = Get-ItemProperty -LiteralPath $_.PSPath -ErrorAction SilentlyContinue
    if ($prop -and $prop.'(default)' -is [string] -and $prop.'(default)' -like "*SOLIDWORKS (2)*") {
        $oldVal = $prop.'(default)'
        $newVal = $oldVal.Replace($old, $new)
        Set-ItemProperty -LiteralPath $_.PSPath -Name '(default)' -Value $newVal
        Write-Host "FIXED: $($_.Name)" -ForegroundColor Green
        Write-Host "  $oldVal -> $newVal"
        $script:fixed++
    }
}

$setupKey = "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\SolidWorks\SOLIDWORKS 2024\Setup"
if (Test-Path $setupKey) {
    $curFolder = (Get-ItemProperty -LiteralPath $setupKey -ErrorAction SilentlyContinue).'SolidWorks Folder'
    if ($curFolder -like "*SOLIDWORKS (2)*") {
        Set-ItemProperty -LiteralPath $setupKey -Name 'SolidWorks Folder' -Value "$new\"
        Write-Host "FIXED Setup\SolidWorks Folder: $curFolder -> $new\" -ForegroundColor Green
        $fixed++
    }
}

Write-Host "`nDone! Total registry entries fixed: $fixed" -ForegroundColor Cyan
Write-Host "Now close any running SLDWORKS.exe and re-test sw_connect in Antigravity." -ForegroundColor Yellow
