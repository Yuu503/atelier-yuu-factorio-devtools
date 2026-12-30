# factorio-profiler を普段の mods フォルダに置く (PowerShell 7)。書くのは mods\factorio-profiler だけ。
#   ./Install-Profiler.ps1 [-Addon <定義.lua>]
#   ./Install-Profiler.ps1 -Uninstall
param(
    [string]$Addon,
    [switch]$Uninstall,
    [string]$ModDirectory = (Join-Path $env:APPDATA "Factorio\mods")
)
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
if (Get-Process factorio -ErrorAction SilentlyContinue) { throw "Factorio が起動中です。終了してから実行してください。" }
if (-not (Test-Path $ModDirectory)) { throw "mods フォルダがありません: $ModDirectory" }
$target = Join-Path $ModDirectory "factorio-profiler"
if (Test-Path $target) {
    $info = Join-Path $target "info.json"
    if (-not (Test-Path $info) -or (Get-Content $info -Raw | ConvertFrom-Json).name -ne "factorio-profiler") {
        throw "$target は factorio-profiler ではないので、触りません。"
    }
    Remove-Item $target -Recurse -Force
}
if ($Uninstall) { "外しました: $target"; return }
Copy-Item (Join-Path $PSScriptRoot "mod\factorio-profiler") $target -Recurse
if ($Addon) { Copy-Item (Resolve-Path $Addon) (Join-Path $target "addon.lua") -Force }
"配置しました: $target"
"起動引数に --instrument-mod factorio-profiler を足すと、表示されます。"
