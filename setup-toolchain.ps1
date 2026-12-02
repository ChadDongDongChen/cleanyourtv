$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\toolchain'
New-Item -ItemType Directory -Force -Path $root | Out-Null

# 1) JDK 17 (Temurin) via Adoptium API
$jdkDir = "$root\jdk17"
if (-not (Test-Path "$jdkDir\bin\java.exe")) {
  Write-Host '== downloading JDK 17 =='
  $asset = (Invoke-RestMethod 'https://api.adoptium.net/v3/assets/latest/17/hotspot?architecture=x64&image_type=jdk&os=windows&vendor=eclipse' -TimeoutSec 60)[0].binary.package.link
  Write-Host "jdk url: $asset"
  Invoke-WebRequest -Uri $asset -OutFile "$root\jdk17.zip" -TimeoutSec 900
  if (Test-Path $jdkDir) { Remove-Item -Recurse -Force $jdkDir }
  Expand-Archive -LiteralPath "$root\jdk17.zip" -DestinationPath "$root\jdk-tmp" -Force
  $inner = Get-ChildItem "$root\jdk-tmp" -Directory | Select-Object -First 1
  Move-Item -LiteralPath $inner.FullName -Destination $jdkDir
  Remove-Item -Recurse -Force "$root\jdk-tmp", "$root\jdk17.zip"
}
Write-Host "JDK: $(& "$jdkDir\bin\java.exe" -version 2>&1 | Select-Object -First 1)"

# 2) Android SDK command line tools
$sdk = 'C:\Users\86186\AppData\Local\Android\Sdk'
New-Item -ItemType Directory -Force -Path "$sdk\cmdline-tools" | Out-Null
if (-not (Test-Path "$sdk\cmdline-tools\latest\bin\sdkmanager.bat")) {
  Write-Host '== downloading cmdline-tools =='
  Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip' -OutFile "$root\cmdline.zip" -TimeoutSec 900
  Expand-Archive -LiteralPath "$root\cmdline.zip" -DestinationPath "$root\cmdline-tmp" -Force
  $latest = Join-Path "$root\cmdline-tmp" 'cmdline-tools'
  if (Test-Path "$sdk\cmdline-tools\latest") { Remove-Item -Recurse -Force "$sdk\cmdline-tools\latest" }
  Move-Item -LiteralPath (Join-Path $latest 'cmdline-tools') -Destination "$sdk\cmdline-tools\latest"
  Remove-Item -Recurse -Force "$root\cmdline-tmp", "$root\cmdline.zip"
}

$env:JAVA_HOME = $jdkDir
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk
$sm = "$sdk\cmdline-tools\latest\bin\sdkmanager.bat"

Write-Host '== accepting licenses =='
('y' * 20) -split '' | Out-Null
cmd /c "echo y| echo y| echo y| echo y| echo y| echo y| echo y| echo y| & `"$sm`" --licenses" 2>&1 | Out-Null
Write-Host '== installing platform 34 + build-tools 34.0.0 + platform-tools =='
& $sm '--install' 'platform-tools' 'platforms;android-34' 'build-tools;34.0.0' 2>&1 | Select-Object -Last 6
Write-Host 'DONE'
