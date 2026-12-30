# 場面の書き方

> 作成日: 2026-12-30 JST
> 更新日: 2026-12-30 JST
> 作成者: Claude Code

場面は、表を返す Lua のファイルです。**撮る対象の MOD のリポジトリに置きます** (機能を変えた時に同じ場所で直せるように)。このリポジトリは特定の MOD に依存しません。

| 項目 | 内容 | 省略時 |
| --- | --- | --- |
| `build(surface, force, place)` | 場面を組む。`place(名前, x, y)` は `raise_built` つきで置く | 必須 |
| `size`、`zoom`、`position` | 画像の大きさ (px)、倍率、中心 | 640x640、1、原点 |
| `start`、`stop`、`every` | 撮り始め、撮り終わり、間隔 (tick) | 60、600、9 |
| `at` | `{[tick] = function(surface) end}` 途中の操作 | なし |
| `report(surface)` | 120 tick ごとにログへ出す文。流れの確認用 | なし |
| `radius`、`tile` | 更地にする範囲と床 | 32、grass-1 |
| `clouds` | `true` で雲の影と霧を写す | 写さない |
| `ticks` | `-NoLaunch` で進める tick (数字で直接書く) | 3600 |

場面を組む前に、地形の上の物を消し、全研究を済ませます。

```powershell
./Capture.ps1 -Scene <場面.lua> -Mods <MOD のフォルダ> -Out <出力.gif> -NoLaunch
```

まず `-NoLaunch` で流れを確かめてから、外して撮ります。撮る間は Factorio の画面が開きます。作業は `run/` の下だけで行い、普段の設定、MOD、セーブは使いません。
