# factorio-profiler を付けてゲームを起動する (PowerShell 7)。設定と MOD は run/ に分けて、普段のものに触れない。
#   ./Profile.ps1 -Mods <MOD のフォルダ>,... [-Addon <定義.lua>] [-Save <セーブ.zip>]
# -Save は写しを読み込む。-NoLaunch は画面なしで動かして、ログを表示する。
param(
    [string[]]$Mods = @(),
    [string]$Addon,
    [string]$Save,
    [switch]$NoLaunch,
    [int]$Ticks = 600,
    [string]$Factorio = "C:\Program Files (x86)\Steam\steamapps\common\Factorio\bin\x64\factorio.exe"
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (Get-Process factorio -ErrorAction SilentlyContinue) { throw "Factorio が起動中です。終了してから実行してください。" }
$run = Join-Path $PSScriptRoot "run\profile"
$modDir = Join-Path $run "mods"
if (Test-Path $run) { Remove-Item $run -Recurse -Force }
New-Item -ItemType Directory -Force $modDir, (Join-Path $run "write") | Out-Null
$profiler = Join-Path $modDir "factorio-profiler"
Copy-Item (Join-Path $PSScriptRoot "mod\factorio-profiler") $profiler -Recurse
$body = if ($Addon) { Get-Content (Resolve-Path $Addon) -Raw } else { "return {}" }
if ($NoLaunch) { $body = "local t = (function()`n$body`nend)()`nt.log = true`nreturn t`n" }
Set-Content (Join-Path $profiler "addon.lua") $body
$names = @()
foreach ($mod in $Mods) {
    $info = Get-Content (Join-Path $mod "info.json") -Raw | ConvertFrom-Json
    Copy-Item $mod (Join-Path $modDir $info.name) -Recurse
    $names += $info.name
}
$all = @("base", "elevated-rails", "quality", "recycler", "space-age") + $names + "factorio-profiler"
@{ mods = @($all | ForEach-Object { @{ name = $_; enabled = $true } }) } | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $modDir "mod-list.json")
$config = Join-Path $run "config.ini"
"[path]`nread-data=__PATH__executable__/../../data`nwrite-data=$((Join-Path $run 'write') -replace '\\','/')`n[graphics]`nfull-screen=false`n" | Set-Content $config
$map = Join-Path $run "profile.zip"
if ($Save) {
    Copy-Item (Resolve-Path $Save) $map
} else {
    $log = (& $Factorio --config $config --mod-directory $modDir --instrument-mod factorio-profiler --create $map 2>&1 | Out-String) -split "`r?`n"
    if (-not (Test-Path $map)) { $log | Select-Object -Last 30; throw "地図の作成に失敗しました。" }
}
if ($NoLaunch) {
    $log = (& $Factorio --config $config --mod-directory $modDir --instrument-mod factorio-profiler --benchmark $map --benchmark-ticks $Ticks --disable-audio 2>&1 | Out-String) -split "`r?`n"
    $log | Where-Object { $_ -match " Error|^Error|stack traceback|control\.lua:" }
    $out = Join-Path $run "write\script-output\factorio-profiler.log"
    if (Test-Path $out) { Get-Content $out -Tail 30 } else { "ログがありません。" }
    return
}
# Steam 版は、直接起動すると引数が渡らないことがある。起動する子にだけ ID を渡して防ぐ。
$env:SteamAppId = "427520"
Start-Process $Factorio -ArgumentList "--config", "`"$config`"", "--mod-directory", "`"$modDir`"", "--instrument-mod", "factorio-profiler", "--load-game", "`"$map`""
