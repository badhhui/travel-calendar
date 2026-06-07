$ErrorActionPreference = 'Stop'

$source = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$target = Join-Path $env:USERPROFILE 'travel_calendar_build'
$flutter = Join-Path $env:USERPROFILE 'development\flutter\bin\flutter.bat'
$androidSdk = Join-Path $env:LOCALAPPDATA 'Android\Sdk'
$javaHome = 'C:\Program Files\Android\Android Studio\jbr'

if (!(Test-Path $flutter)) {
  throw "Flutter not found at $flutter"
}

if (Test-Path $target) {
  $resolvedTarget = (Resolve-Path $target).Path
  $expectedTarget = Join-Path $env:USERPROFILE 'travel_calendar_build'
  if ($resolvedTarget -ne $expectedTarget) {
    throw "Unexpected build target: $resolvedTarget"
  }
  Remove-Item -LiteralPath $target -Recurse -Force
}

New-Item -ItemType Directory -Force -Path $target | Out-Null
Get-ChildItem -LiteralPath $source -Force |
  Where-Object { $_.Name -notin @('.dart_tool', 'build', 'dist') } |
  ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination $target -Recurse -Force
  }

$env:JAVA_HOME = $javaHome
$env:ANDROID_HOME = $androidSdk
$env:ANDROID_SDK_ROOT = $androidSdk
$env:Path = @(
  (Join-Path $env:USERPROFILE 'development\flutter\bin'),
  (Join-Path $androidSdk 'cmdline-tools\latest\bin'),
  (Join-Path $androidSdk 'platform-tools'),
  (Join-Path $javaHome 'bin'),
  $env:Path
) -join ';'

Push-Location $target
try {
  & $flutter pub get
  & $flutter build apk --release
}
finally {
  Pop-Location
}

$dist = Join-Path $source 'dist'
New-Item -ItemType Directory -Force -Path $dist | Out-Null
$apk = Join-Path $target 'build\app\outputs\flutter-apk\app-release.apk'
$dest = Join-Path $dist 'travel-calendar-release.apk'
Copy-Item -LiteralPath $apk -Destination $dest -Force

$file = Get-Item -LiteralPath $dest
$hash = Get-FileHash -Algorithm SHA256 -LiteralPath $dest
Write-Host "APK: $($file.FullName)"
Write-Host "Size MB: $([Math]::Round($file.Length / 1MB, 2))"
Write-Host "SHA256: $($hash.Hash)"
