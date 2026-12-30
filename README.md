# Atelier Yuu Factorio Devtools

> 作成日: 2026-12-30 JST
> 更新日: 2026-12-31 JST
> 作成者: Claude Code

Factorio の MOD 開発用の内部ツールです。紹介用の画像と GIF を場面の台本から撮り直す `factorio-studio` と、MOD ごとのスクリプト時間を表示する `factorio-profiler` があります。MOD ポータルでは配布しません。知見の共有のために公開しています。
Internal tools for Factorio mod development: scripted screenshot and GIF capture, and a per-mod script time overlay. Not published on the mod portal.

```powershell
./Setup.ps1
./Capture.ps1 -Scene scenes/example.lua -Out run/example.png
./Profile.ps1 -Mods <MOD のフォルダ>
```

| 文書 | |
| --- | --- |
| [場面の書き方](docs/scenes.md) | 台本の項目、実行の仕方 |
| [負荷の表示](docs/profiler.md) | 起動の仕方、測れる範囲 |
| [知見](docs/notes.md) | 撮影の仕組みと、はまりどころ |

MIT
