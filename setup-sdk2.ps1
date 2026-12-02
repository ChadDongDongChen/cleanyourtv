$ErrorActionPreference = 'Continue'
$sdk = 'C:\Users\86186\AppData\Local\Android\Sdk'
$env:JAVA_HOME = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\toolchain\jdk17'
$env:ANDROID_HOME = $sdk
$env:ANDROID_SDK_ROOT = $sdk
$sm = "$sdk\cmdline-tools\latest\bin\sdkmanager.bat"
Write-Host '== install packages =='
& $sm '--install' 'platform-tools' 'platforms;android-34' 'build-tools;34.0.0' 2>&1 | Select-Object -Last 10
Write-Host '== verify =='
Test-Path "$sdk\platforms\android-34\android.jar"
Test-Path "$sdk\build-tools\34.0.0\aapt2.exe"
Write-Host 'SDK DONE'
