# factorio-profiler を普段の mods フォルダに置く (PowerShell 7)。書くのは mods\factorio-profiler と、
# -Shortcut を付けた時のデスクトップのショートカットだけ。
#   ./Install-Profiler.ps1 [-Addon <定義.lua>] [-Shortcut]
#   ./Install-Profiler.ps1 -Uninstall
param(
    [string]$Addon,
    [switch]$Uninstall,
    [switch]$Shortcut,
    [string]$ModDirectory = (Join-Path $env:APPDATA "Factorio\mods")
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (Get-Process factorio -ErrorAction SilentlyContinue) { throw "Factorio が起動中です。終了してから実行してください。" }
if (-not (Test-Path $ModDirectory)) { throw "mods フォルダがありません: $ModDirectory" }
$target = Join-Path $ModDirectory "factorio-profiler"
$link = Join-Path ([Environment]::GetFolderPath("Desktop")) "Factorio (profiler).lnk"
if (Test-Path $target) {
    $info = Join-Path $target "info.json"
    if (-not (Test-Path $info) -or (Get-Content $info -Raw | ConvertFrom-Json).name -ne "factorio-profiler") {
        throw "$target は factorio-profiler ではないので、触りません。"
    }
    Remove-Item $target -Recurse -Force
}
if ($Uninstall) {
    if (Test-Path $link) { Remove-Item $link }
    "外しました: $target"; return
}
Copy-Item (Join-Path $PSScriptRoot "mod\factorio-profiler") $target -Recurse
if ($Addon) { Copy-Item (Resolve-Path $Addon) (Join-Path $target "addon.lua") -Force }
"配置しました: $target"
if ($Shortcut) {
    $item = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
    $item.TargetPath = Join-Path $PSScriptRoot "Start-Profiling.cmd"
    $item.WorkingDirectory = $PSScriptRoot
    $item.WindowStyle = 7  # コマンドの窓は最小化する
    $game = "C:\Program Files (x86)\Steam\steamapps\common\Factorio\bin\x64\factorio.exe"
    if (Test-Path $game) { $item.IconLocation = "$game,0" }
    $item.Save()
    "ショートカットを作りました: $link"
}
"Start-Profiling.cmd (か起動引数 --instrument-mod factorio-profiler) で起動すると、表示されます。"
