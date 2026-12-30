# 場面を撮って GIF か WebP (出力の拡張子で決まる。1 枚だけの場面は PNG) にする (PowerShell 7)。ゲームの画面が開き、撮り終わると閉じる。
#   ./Capture.ps1 -Scene <場面.lua> -Mods <MOD のフォルダ>,... -Out <出力.gif>
# -NoLaunch は撮らずに、場面の流れだけを画面なしで確かめる。
# -Profile は factorio-profiler を付け、場面から負荷の数値を画面に描けるようにする。-Addon は Profile.ps1 と同じ定義。
param(
    [Parameter(Mandatory)][string]$Scene,
    [string[]]$Mods = @(),
    [string]$Out,
    [int]$Width = 480,
    [int]$Delay = 100,
    [switch]$NoLaunch,
    [switch]$Profile,
    [string]$Addon,
    [string]$Factorio = "C:\Program Files (x86)\Steam\steamapps\common\Factorio\bin\x64\factorio.exe"
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (Get-Process factorio -ErrorAction SilentlyContinue) { throw "Factorio が起動中です。終了してから実行してください。" }
if (-not $NoLaunch -and -not $Out) { throw "-Out に出力先を指定してください。" }
$python = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
if (-not $NoLaunch -and -not (Test-Path $python)) { throw "先に Setup.ps1 を実行してください。" }
$sceneText = Get-Content (Resolve-Path $Scene) -Raw
$match = [regex]::Match($sceneText, 'ticks\s*=\s*(\d+)')
$run = Join-Path $PSScriptRoot "run"
$modDir = Join-Path $run "mods"
if (Test-Path $run) { Get-ChildItem $run -Force | Remove-Item -Recurse -Force }
New-Item -ItemType Directory -Force $modDir, (Join-Path $run "write") | Out-Null
$studio = Join-Path $modDir "factorio-studio"
Copy-Item (Join-Path $PSScriptRoot "mod\factorio-studio") $studio -Recurse
Set-Content (Join-Path $studio "scene.lua") $sceneText
$names = @()
foreach ($mod in $Mods) {
    $info = Get-Content (Join-Path $mod "info.json") -Raw | ConvertFrom-Json
    Copy-Item $mod (Join-Path $modDir $info.name) -Recurse
    $names += $info.name
}
@{ name = "factorio-studio"; version = "0.1.0"; title = "Factorio Studio"; author = "Yuu503"; factorio_version = "2.1"
   dependencies = @("base", "space-age") + $names } | ConvertTo-Json | Set-Content (Join-Path $studio "info.json")
$extra = @()
if ($Profile) {
    Copy-Item (Join-Path $PSScriptRoot "mod\factorio-profiler") (Join-Path $modDir "factorio-profiler") -Recurse
    if ($Addon) { Copy-Item (Resolve-Path $Addon) (Join-Path $modDir "factorio-profiler\addon.lua") -Force }
    $names += "factorio-profiler"
    $extra = @("--instrument-mod", "factorio-profiler")
    $info = Get-Content (Join-Path $studio "info.json") -Raw | ConvertFrom-Json
    $info.dependencies += "factorio-profiler"
    $info | ConvertTo-Json | Set-Content (Join-Path $studio "info.json")
}
$all = @("base", "elevated-rails", "quality", "recycler", "space-age") + $names + "factorio-studio"
@{ mods = @($all | ForEach-Object { @{ name = $_; enabled = $true } }) } | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $modDir "mod-list.json")
$config = Join-Path $run "config.ini"
"[path]`nread-data=__PATH__executable__/../../data`nwrite-data=$((Join-Path $run 'write') -replace '\\','/')`n[graphics]`nfull-screen=false`n" | Set-Content $config
$save = Join-Path $run "studio.zip"
$log = (& $Factorio --config $config --mod-directory $modDir @extra --create $save 2>&1 | Out-String) -split "`r?`n"
if (-not (Test-Path $save)) { $log | Select-Object -Last 30; throw "地図の作成に失敗しました。" }
if ($NoLaunch) {
    $ticks = if ($match.Success) { [int]$match.Groups[1].Value } else { 3600 }
    $log = (& $Factorio --config $config --mod-directory $modDir @extra --benchmark $save --benchmark-ticks $ticks --disable-audio 2>&1 | Out-String) -split "`r?`n"
    $log | Where-Object { $_ -match "STUDIO| Error|stack traceback" } | ForEach-Object { $_ -replace '.*control.lua:\d+: ', '' }
    return
}
# Steam 版は、直接起動すると Steam 経由で起動し直して引数が渡らないことがある。起動する子にだけ ID を渡して防ぐ。
$env:SteamAppId = "427520"
$process = Start-Process $Factorio -PassThru -ArgumentList (@("--config", "`"$config`"", "--mod-directory", "`"$modDir`"", "--load-game", "`"$save`"", "--disable-audio") + $extra)
$done = Join-Path $run "write\script-output\capture\done.txt"
$limit = (Get-Date).AddMinutes(5)
while (-not (Test-Path $done) -and (Get-Date) -lt $limit -and -not $process.HasExited) { Start-Sleep -Seconds 2 }
if (-not $process.HasExited) { Stop-Process -Id $process.Id }  # 止めるのは、ここで起動したものだけ
if (-not (Test-Path $done)) { throw "撮影が終わりませんでした。ログ: $(Join-Path $run 'write\factorio-current.log')" }
& $python -I (Join-Path $PSScriptRoot "make_gif.py") (Split-Path $done) ([IO.Path]::GetFullPath($Out, (Get-Location).Path)) $Width $Delay
if ($LASTEXITCODE) { throw "画像の変換に失敗しました。" }
