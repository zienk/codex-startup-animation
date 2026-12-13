$ErrorActionPreference='Stop'
$base=Join-Path $env:TEMP ("Animation Test "+[guid]::NewGuid())
$root=Join-Path $base 'App'
$desktop=New-Item -Type Directory "$base\Desktop"
$link="$desktop\Codex Embedded.lnk"
Set-Content $link 'unrelated'
try { & "$PSScriptRoot\Install.ps1" -Root $root -Desktop $desktop } catch {if ($_.Exception.Message -notlike '*shortcut collision*'){throw}}
if ((Get-Content $link) -ne 'unrelated') {throw 'collision'}
Remove-Item -LiteralPath $link
New-Item -Type Directory $root | Out-Null
Set-Content "$root\.codex-embedded-v1" 'wrong'
$blocked=$false
try { & "$PSScriptRoot\Install.ps1" -Root $root -Desktop $desktop } catch {if ($_.Exception.Message -notlike '*Unrelated folder*'){throw};$blocked=$true}
if (!$blocked) {throw 'invalid marker accepted'}
Remove-Item -LiteralPath "$root\.codex-embedded-v1"
[IO.Directory]::Delete($root)
1..2 | ForEach-Object { & "$PSScriptRoot\Install.ps1" -Root $root -Desktop $desktop }
if (!(Test-Path $link) -or !(Test-Path "$root\Launcher.exe")) {throw 'missing'}
Set-Content "$root\keep.txt" 'mine'
& "$PSScriptRoot\Uninstall.ps1" -Root $root -Desktop $desktop
if ((Test-Path $link) -or (Test-Path "$root\Launcher.exe") -or !(Test-Path "$root\keep.txt")) {throw 'cleanup'}
'Install tests passed'
