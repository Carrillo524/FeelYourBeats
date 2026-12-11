param(
    [string]$Jdk17Path = "C:\Program Files\Java\jdk-17",
    [string]$AndroidSdkPath = "C:\Android\Sdk",
    [string]$GodotTemplateZip = "$env:APPDATA\Godot\export_templates\4.7.2.stable\android_source.zip"
)

$ErrorActionPreference = "Stop"

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$addonRoot = Split-Path -Parent $scriptDir
$buildDir = Join-Path $scriptDir "build_tmp"
$classesDir = Join-Path $buildDir "classes"
$aarStageDir = Join-Path $buildDir "aar_stage"

$javac = Join-Path $Jdk17Path "bin\javac.exe"
$jarExe = Join-Path $Jdk17Path "bin\jar.exe"
if (-not (Test-Path $javac)) { throw "JDK 17 javac not found at $javac" }
if (-not (Test-Path $GodotTemplateZip)) { throw "Godot android_source.zip not found at $GodotTemplateZip" }

$platformDirs = Get-ChildItem (Join-Path $AndroidSdkPath "platforms") -Directory | Sort-Object Name -Descending
if ($platformDirs.Count -eq 0) { throw "No Android SDK platform found under $AndroidSdkPath\platforms" }
$androidJar = Join-Path $platformDirs[0].FullName "android.jar"
if (-not (Test-Path $androidJar)) { throw "android.jar not found at $androidJar" }

if (Test-Path $buildDir) { Remove-Item -Recurse -Force $buildDir }
New-Item -ItemType Directory -Force -Path $classesDir | Out-Null
New-Item -ItemType Directory -Force -Path $aarStageDir | Out-Null

Add-Type -AssemblyName System.IO.Compression.FileSystem
$godotAar = Join-Path $buildDir "godot-lib.aar"
$godotJar = Join-Path $buildDir "godot-classes.jar"
$tplZip = [System.IO.Compression.ZipFile]::OpenRead($GodotTemplateZip)
try {
    $aarEntry = $tplZip.GetEntry("libs/release/godot-lib.template_release.aar")
    if (-not $aarEntry) { throw "godot-lib.template_release.aar not found in $GodotTemplateZip" }
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($aarEntry, $godotAar, $true)
} finally {
    $tplZip.Dispose()
}

$aarZip = [System.IO.Compression.ZipFile]::OpenRead($godotAar)
try {
    $jarEntry = $aarZip.GetEntry("classes.jar")
    if (-not $jarEntry) { throw "classes.jar not found in godot-lib.aar" }
    [System.IO.Compression.ZipFileExtensions]::ExtractToFile($jarEntry, $godotJar, $true)
} finally {
    $aarZip.Dispose()
}

$javaSrc = Join-Path $scriptDir "com\feelyourbeats\audiodecoder\FybAudioDecoderPlugin.java"
Write-Output "Compiling $javaSrc with JDK 17 against $androidJar ..."
& $javac --release 17 -cp "$androidJar;$godotJar" -d $classesDir $javaSrc
if ($LASTEXITCODE -ne 0) { throw "javac compilation failed with exit code $LASTEXITCODE" }

$outClassesJar = Join-Path $aarStageDir "classes.jar"
& $jarExe cf $outClassesJar -C $classesDir .
if ($LASTEXITCODE -ne 0) { throw "jar packaging failed with exit code $LASTEXITCODE" }

Copy-Item (Join-Path $scriptDir "AndroidManifest.xml") (Join-Path $aarStageDir "AndroidManifest.xml") -Force
Set-Content -Path (Join-Path $aarStageDir "R.txt") -Value "" -NoNewline

$debugDir = Join-Path $addonRoot "bin\debug"
$releaseDir = Join-Path $addonRoot "bin\release"
New-Item -ItemType Directory -Force -Path $debugDir | Out-Null
New-Item -ItemType Directory -Force -Path $releaseDir | Out-Null

$releaseAar = Join-Path $releaseDir "fyb_audio_decoder-release.aar"
$debugAar = Join-Path $debugDir "fyb_audio_decoder-debug.aar"
if (Test-Path $releaseAar) { Remove-Item -Force $releaseAar }
if (Test-Path $debugAar) { Remove-Item -Force $debugAar }

[System.IO.Compression.ZipFile]::CreateFromDirectory($aarStageDir, $releaseAar, [System.IO.Compression.CompressionLevel]::Optimal, $false)
Copy-Item $releaseAar $debugAar -Force

Remove-Item -Recurse -Force $buildDir
Write-Output "SUCCESS: Built $releaseAar and $debugAar"
