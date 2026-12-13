$ErrorActionPreference='Stop'
. "$PSScriptRoot\Host.ps1"
$app=Get-CodexHost
if ($app.State -eq 'Running') {
    Start-Process explorer.exe -ArgumentList "shell:AppsFolder\$($app.AppId)"
    exit 0
}
if ($app.State -ne 'Ready') {throw 'Supported Microsoft Store package not found.'}
if (!(Test-Path -LiteralPath $app.Node)) {
    Start-Process explorer.exe -ArgumentList "shell:AppsFolder\$($app.AppId)"
    throw 'Bundled Node missing.'
}
$listener=[Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback,0)
$listener.Start()
$port=$listener.LocalEndpoint.Port
$listener.Stop()
$proc=Start-Process -FilePath $app.Path -ArgumentList "--remote-debugging-address=127.0.0.1 --remote-debugging-port=$port" -PassThru
$deadline=(Get-Date).AddSeconds(30)
do {
    if ($proc.HasExited) {throw 'The new process exited or redirected to an existing window.'}
    $rows=@(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue)
    if ($rows.Count) {
        if ($rows.Count -ne 1 -or $rows[0].LocalAddress -ne '127.0.0.1' -or $rows[0].OwningProcess -ne $proc.Id -or $proc.HasExited) {
            throw 'Window ownership check failed.'
        }
        & $app.Node "$PSScriptRoot\start.mjs" $port
        exit $LASTEXITCODE
    }
    Start-Sleep -Milliseconds 250
} while ((Get-Date) -lt $deadline)
throw 'This build did not enable the local renderer interface.'
