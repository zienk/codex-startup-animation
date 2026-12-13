$files=@(
 'index.html','animation.js','style.css','image-settings.js',
 'assets\avatar.jpg','assets\artwork.jpg','assets\contours.js',
 'extension\cdp.mjs','extension\payload.mjs','extension\renderer.mjs','extension\wallpaper.css',
 'windows\Host.ps1','windows\Launch.ps1','windows\start.mjs','windows\view.mjs',
 'windows\Files.ps1','windows\Uninstall.ps1'
)
$link=Join-Path $Desktop 'Codex Embedded.lnk'
$exe=Join-Path $Root 'Launcher.exe'
$marker=Join-Path $Root '.codex-embedded-v1'
$shell=New-Object -ComObject WScript.Shell
$shortcut=$shell.CreateShortcut($link)
