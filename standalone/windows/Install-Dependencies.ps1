$ErrorActionPreference = "Stop"
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$toolsDir = Join-Path $scriptDir "tools"
New-Item -ItemType Directory -Force -Path $toolsDir | Out-Null

Write-Host "[1/2] Downloading yt-dlp..." -ForegroundColor Cyan
$ytDlpPath = Join-Path $toolsDir "yt-dlp.exe"
Invoke-WebRequest -UseBasicParsing `
    -Uri "https://github.com/yt-dlp/yt-dlp/releases/latest/download/yt-dlp.exe" `
    -OutFile $ytDlpPath

Write-Host "[2/2] Downloading FFmpeg essentials..." -ForegroundColor Cyan
$zipPath = Join-Path $toolsDir "ffmpeg.zip"
$extractPath = Join-Path $toolsDir "ffmpeg"
Invoke-WebRequest -UseBasicParsing `
    -Uri "https://www.gyan.dev/ffmpeg/builds/ffmpeg-release-essentials.zip" `
    -OutFile $zipPath

if (Test-Path $extractPath) {
    Remove-Item -Recurse -Force $extractPath
}
Expand-Archive -Force -Path $zipPath -DestinationPath $extractPath
Remove-Item -Force $zipPath

$ffmpegExe = Get-ChildItem -Path $extractPath -Filter "ffmpeg.exe" -Recurse | Select-Object -First 1
if (-not $ffmpegExe) {
    throw "FFmpeg download completed but ffmpeg.exe was not found."
}

Set-Content -Encoding UTF8 -Path (Join-Path $toolsDir "ffmpeg-path.txt") -Value $ffmpegExe.DirectoryName
Write-Host "Dependencies installed in: $toolsDir" -ForegroundColor Green
