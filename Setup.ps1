# GIF 化に使う Pillow を、このフォルダの .venv だけに入れる (PowerShell 7、Python 3)。
param([string]$Python)  # 省略すると py、python3、python の順に、動くものを使う
$ErrorActionPreference = "Stop"
if (-not $Python) {
    $Python = "py", "python3", "python" | Where-Object { (Get-Command $_ -ErrorAction SilentlyContinue) -and (& $_ -c "print(1)" 2>$null) -eq "1" } | Select-Object -First 1
}
if (-not $Python) { throw "Python 3 が見つかりません。-Python で指定してください。" }
& $Python -m venv (Join-Path $PSScriptRoot ".venv")
$venv = Join-Path $PSScriptRoot ".venv\Scripts\python.exe"
if (-not (Test-Path $venv)) { throw "仮想環境を作れませんでした。" }
& $venv -m pip install --only-binary=:all: pillow
if ($LASTEXITCODE) { throw "Pillow を入れられませんでした。" }
