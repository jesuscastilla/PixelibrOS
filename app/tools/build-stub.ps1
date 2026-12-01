# Compila el esqueleto de PixelibrCore (javac + d8 + aapt2 + apksigner) sin Gradle.
# Salida: gsi/downloads/PixelibrCore/PixelibrCore.apk
$ErrorActionPreference = 'Stop'
$sdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$bt = Join-Path $sdk 'build-tools\37.0.0'
$jar = Join-Path $sdk 'platforms\android-37.0\android.jar'
$root = 'g:\PixelibrOS\app'
$out = 'g:\PixelibrOS\gsi\downloads\PixelibrCore'
$javac = if (Get-Command javac -ErrorAction SilentlyContinue) { 'javac' } else {
    'C:\Program Files\Eclipse Adoptium\jdk-21.0.13.9-hotspot\bin\javac.exe' }

New-Item -ItemType Directory -Force -Path $out | Out-Null
$classes = Join-Path $out 'classes'
New-Item -ItemType Directory -Force -Path $classes | Out-Null
$src = Join-Path $root 'src\main\java\io\pixelibr\core\MainActivity.java'
$man = Join-Path $root 'src\main\AndroidManifest.xml'

& $javac -source 11 -target 11 -classpath $jar -d $classes $src
if ($LASTEXITCODE -ne 0) { throw 'javac failed' }
& (Join-Path $bt 'd8.bat') --release --lib $jar --output $out (Join-Path $classes 'io\pixelibr\core\MainActivity.class')
& (Join-Path $bt 'aapt2.exe') link -o (Join-Path $out 'PixelibrCore-unsigned.apk') -I $jar --manifest $man
& jar uf (Join-Path $out 'PixelibrCore-unsigned.apk') -C $out classes.dex
& (Join-Path $bt 'apksigner.bat') sign `
    --ks 'g:\PixelibrOS\gsi\downloads\overlays\pixelibr.jks' `
    --ks-pass pass:pixelibr --key-pass pass:pixelibr `
    --out (Join-Path $out 'PixelibrCore.apk') (Join-Path $out 'PixelibrCore-unsigned.apk')
Write-Output ('BUILT PixelibrCore.apk ({0} bytes)' -f (Get-Item (Join-Path $out 'PixelibrCore.apk')).Length)
