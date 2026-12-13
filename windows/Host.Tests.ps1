$ErrorActionPreference='Stop'
. "$PSScriptRoot\Host.ps1"
if ((Resolve-CodexHost $null @()).State -ne 'Missing') {throw 'missing'}
foreach ($v in '1','2') {
    $pkg = [pscustomobject]@{InstallLocation="C:\Apps With Spaces\$v";Version=$v;PackageFamilyName='OpenAI.Codex_2p2nqsd0c76g0';SignatureKind='Store'}
    $exe = "$($pkg.InstallLocation)\app\ChatGPT.exe"
    $result = Resolve-CodexHost $pkg @()
    if ($result.Path -ne $exe -or $result.State -ne 'Ready') {throw 'path'}
    if ((Resolve-CodexHost $pkg @($exe)).State -ne 'Running') {throw 'running'}
    $pkg.SignatureKind='None'
    if ((Resolve-CodexHost $pkg @()).State -ne 'Unsupported') {throw 'unsigned'}
}
'Host tests passed'
