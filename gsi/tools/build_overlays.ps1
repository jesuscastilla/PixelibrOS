# Compila y firma los overlays RRO de vendor/pc/ui con aapt2 + apksigner
# (para inyectarlos en la GSI de Google, vía de repack, sin árbol completo).
$ErrorActionPreference = 'Stop'
$sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$aapt2 = Join-Path $sdk 'build-tools\37.0.0\aapt2.exe'
$apksigner = Join-Path $sdk 'build-tools\37.0.0\apksigner.bat'
$jar = Join-Path $sdk 'platforms\android-37.0\android.jar'
$overlaySrc = 'g:\PixelibrOS\sources\android_vendor_pc_ui\overlay'
$out = 'g:\PixelibrOS\gsi\downloads\overlays'

New-Item -ItemType Directory -Force -Path $out | Out-Null
if (-not (Test-Path (Join-Path $out 'pixelibr.jks'))) {
    keytool -genkeypair -keystore (Join-Path $out 'pixelibr.jks') -alias overlays `
        -keyalg RSA -keysize 2048 -validity 10000 -storepass pixelibr -keypass pixelibr `
        -dname 'CN=PixelibrOS Overlays' | Out-Null
}

$count = 0
Get-ChildItem $overlaySrc -Directory |
    Where-Object { $_.Name -ne 'PcLoginFrameworkOverlay' } |
    ForEach-Object {
        $name = $_.Name
        $res = Join-Path $_.FullName 'res'
        $man = Join-Path $_.FullName 'AndroidManifest.xml'
        if (-not (Test-Path $res)) { Write-Output "SKIP $name (sin res)"; return }
        $tmp = Join-Path $out "$name-res.zip"
        & $aapt2 compile --dir $res -o $tmp
        & $aapt2 link -o (Join-Path $out "$name.apk") -I $jar --manifest $man $tmp
        & $apksigner sign --ks (Join-Path $out 'pixelibr.jks') --ks-pass pass:pixelibr `
            --key-pass pass:pixelibr --out (Join-Path $out "$name-signed.apk") (Join-Path $out "$name.apk")
        Write-Output ("BUILT {0} ({1} bytes)" -f $name, (Get-Item (Join-Path $out "$name-signed.apk")).Length)
        $script:count++
    }
Write-Output "TOTAL=$count"
