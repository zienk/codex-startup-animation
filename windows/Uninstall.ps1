param($Root="$env:LOCALAPPDATA\CodexEmbedded",$Desktop=[Environment]::GetFolderPath('Desktop'))
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Files.ps1"
if (!(Test-Path -LiteralPath $marker) -or (Get-Content -LiteralPath $marker) -ne 'Codex Embedded') {throw 'Installation not found'}
if ((Test-Path -LiteralPath $link) -and $shortcut.TargetPath -eq $exe) {Remove-Item -LiteralPath $link}
foreach ($file in ($files + 'Launcher.exe' + '.codex-embedded-v1')) {
    $path=Join-Path $Root $file
    if (Test-Path -LiteralPath $path -PathType Leaf) {Remove-Item -LiteralPath $path}
}
foreach ($dir in 'windows','assets','extension','') {
    $path=Join-Path $Root $dir
    if ((Test-Path -LiteralPath $path) -and !(Get-ChildItem -LiteralPath $path -Force)) {[IO.Directory]::Delete($path)}
}
