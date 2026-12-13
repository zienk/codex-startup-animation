param($Root="$env:LOCALAPPDATA\CodexEmbedded",$Desktop=[Environment]::GetFolderPath('Desktop'))
$ErrorActionPreference='Stop'
. "$PSScriptRoot\Files.ps1"
if ((Test-Path -LiteralPath $link) -and $shortcut.TargetPath -ne $exe) {throw 'Shortcut collision'}
if ((Test-Path -LiteralPath $Root) -and (!(Test-Path -LiteralPath $marker -PathType Leaf) -or (Get-Content -LiteralPath $marker -Raw).Trim() -cne 'Codex Embedded')) {throw 'Unrelated folder'}
$source=Split-Path $PSScriptRoot
. "$PSScriptRoot\Host.ps1"
$app=Get-CodexHost
if (!$app.Node -or !(Test-Path -LiteralPath $app.Node)) {throw 'Install the Microsoft Store version of Codex first.'}
$compiler="$env:windir\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
if (!(Test-Path $compiler)) {throw 'Missing .NET Framework compiler'}
New-Item -Type Directory -Force $Root | Out-Null
Set-Content -LiteralPath $marker 'Codex Embedded'
foreach ($file in $files) {
    $dest=Join-Path $Root $file
    New-Item -Type Directory -Force (Split-Path $dest) | Out-Null
    Copy-Item -LiteralPath (Join-Path $source $file) -Destination $dest -Force
}
& $compiler /nologo /target:winexe "/out:$exe" "$PSScriptRoot\Launcher.cs"
if ($LASTEXITCODE) {throw 'Launcher compilation failed'}
$shortcut.TargetPath=$exe
$shortcut.WorkingDirectory=$Root
$shortcut.Description='Codex Embedded - experimental local animation'
$shortcut.Save()
"Installed $link"
