$ErrorActionPreference = 'Continue'
$repo = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\cleanyourtv-main\launcher'
$env:JAVA_HOME = 'C:\Users\86186\Doubao\chats\2026-11-22\new-chat\toolchain\jdk17'
$env:ANDROID_HOME = 'C:\Users\86186\AppData\Local\Android\Sdk'
$env:ANDROID_SDK_ROOT = $env:ANDROID_HOME
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
Set-Location $repo
"sdk.dir=C:\\Users\\86186\\AppData\\Local\\Android\\Sdk" | Out-File -Encoding ascii "local.properties"
Write-Host '== gradle assembleRelease =='
& .\gradlew.bat assembleRelease --console=plain --no-daemon 2>&1 | Select-Object -Last 40
Write-Host "exit=$LASTEXITCODE"
Get-ChildItem .\app\build\outputs\apk\release -ErrorAction SilentlyContinue | Select-Object Name,Length
