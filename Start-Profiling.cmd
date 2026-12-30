@echo off
rem 普段の設定と MOD のまま、計測付きで Factorio を起動する。Steam は起動しておく。
chcp 65001 >nul
if not defined FACTORIO set "FACTORIO=C:\Program Files (x86)\Steam\steamapps\common\Factorio\bin\x64\factorio.exe"
if not exist "%APPDATA%\Factorio\mods\factorio-profiler\info.json" goto :noprofiler
if not exist "%FACTORIO%" goto :nogame
rem 直接起動すると Steam 経由で起動し直して引数が渡らないことがあるので、ID を渡す。
set "SteamAppId=427520"
start "" "%FACTORIO%" --instrument-mod factorio-profiler
exit /b 0

:noprofiler
echo factorio-profiler が mods フォルダにありません。先に Install-Profiler.ps1 を実行してください。
pause
exit /b 1

:nogame
echo Factorio が見つかりません。環境変数 FACTORIO に factorio.exe の場所を指定してください。
pause
exit /b 1
