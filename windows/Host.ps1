function Resolve-CodexHost($Package, [string[]]$RunningPaths) {
    if (!$Package) {return @{State='Missing'}}
    if ($Package.PackageFamilyName -ne 'OpenAI.Codex_2p2nqsd0c76g0' -or $Package.SignatureKind -ne 'Store') {
        return @{State='Unsupported'}
    }
    $exe = Join-Path $Package.InstallLocation 'app\ChatGPT.exe'
    $state = if ($RunningPaths -contains $exe) {'Running'} else {'Ready'}
    return [pscustomobject]@{
        State=$state
        Path=$exe
        Version=$Package.Version
        Node=Join-Path $Package.InstallLocation 'app\resources\cua_node\bin\node.exe'
        AppId=$Package.PackageFamilyName+'!App'
    }
}
function Get-CodexHost {
    $pkg = Get-AppxPackage -Name OpenAI.Codex
    Resolve-CodexHost $pkg @(Get-Process ChatGPT -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Path)
}
