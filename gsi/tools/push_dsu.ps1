# Empuja el paquete DSU a la tablet y recuerda como instalarlo.
param([string]$Zip = 'F:\pixelibr\downloads\pixelibr_gsi_gms.zip')
if (-not (Test-Path $Zip)) { throw "No existe $Zip" }
adb -t 1 push $Zip /sdcard/Download/pixelibr_gsi_gms.zip
Write-Output 'Subido a /sdcard/Download/pixelibr_gsi_gms.zip'
Write-Output 'Ahora (requiere bootloader desbloqueado):'
Write-Output '  1. Abre DSU Sideloader y selecciona ese zip.'
Write-Output '  2. Instala y reinicia cuando lo pida.'
Write-Output '  3. Para volver: reinicia, o `adb shell gsi_tool disable`.'
