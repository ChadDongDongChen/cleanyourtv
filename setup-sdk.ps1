$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$root = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\toolchain'
$jdkDir = "$root\jdk17"
$sdk = 'C:\Users\86186\AppData\Local\Android\Sdk'
New-Item -ItemType Directory -Force -Path "$sdk\cmdline-tools" | Out-Null
if (-not (Test-Path "$sdk\cmdline-tools\latest\bin\sdkmanager.bat")) {
  Write-Host '== downloading cmdline-tools =='
  Invoke-WebRequest -Uri 'https://dl.google.com/android/repository/commandlinetools-win-11076708_latest.zip' -OutFile "$root\cmdline.zip" -TimeoutSec 900
  Expand-Archive -LiteralPath "$root\cmdline.zip" -DestinationPath "$root\cmdline-tmp" -Force
  $src = Join-Path "$root\cmdline-tmp" 'cmdline-tools\cmdline-tools'
  if (Test-Path "$sdk\cmdline-tools\latest") { Remove-Item -Recurse -Force "$sdk\cmdline-tools\latest" }
  Move-Item -LiteralPath $src -Destination "$sdk\cmdline-tools\latest"
  Remove-Item -Recurse -Force "$root\cmdline-tmp", "$root\cmdline.zip"
}
$env:JAVA_HOME = $jdkDir
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk
$sm = "$sdk\cmdline-tools\latest\bin\sdkmanager.bat"
Write-Host '== accept licenses =='
$job = Start-Job -ScriptBlock {
  param($sm,$jh)
  $env:JAVA_HOME=$jh
  1..40 | ForEach-Object { 'y' } | & $sm --licenses 2>&1 | Out-Null
} -ArgumentList $sm,$jdkDir
Wait-Job $job -Timeout 300 | Out-Null
Receive-Job $job | Out-Null
Remove-Job $job -Force
Write-Host '== install packages =='
& $sm '--install' 'platform-tools' 'platforms;android-34' 'build-tools;34.0.0' 2>&1 | Select-Object -Last 8
Write-Host '== verify =='
Test-Path "$sdk\platforms\android-34\android.jar"
Test-Path "$sdk\build-tools\34.0.0\aapt2.exe"
Write-Host 'SDK DONE'
