# 負荷の表示 (factorio-profiler)

> 作成日: 2026-12-31 JST
> 更新日: 2026-12-31 JST
> 作成者: Claude Code

MOD ごとのスクリプト時間を、ゲーム中に表示する道具です。依存は本体だけです。Factorio の Instrument Mode を使うので、調べる MOD に手を入れる必要はありません。

## 使い方

分けた環境で起動する場合 (普段の設定、MOD、セーブに触れません):

```powershell
./Profile.ps1 -Mods <MOD のフォルダ>,... [-Addon <定義.lua>] [-Save <セーブ.zip>]
```

- `-Save` はセーブの写しを読み込みます。そのセーブが使う MOD は、`-Mods` に指定してください。
- `-NoLaunch` は画面なしで `-Ticks` の間だけ動かして、ログを表示します。

普段の環境で使う場合は、mods フォルダに配置します。書くのは `factorio-profiler` のフォルダだけです。

```powershell
./Install-Profiler.ps1 [-Addon <定義.lua>] [-Shortcut]
./Install-Profiler.ps1 -Uninstall
```

調べる時は `Start-Profiling.cmd` をダブルクリックします (`-Shortcut` を付けると、デスクトップにショートカットを作ります)。Steam は起動しておいてください。Steam の「起動オプション」に `--instrument-mod factorio-profiler` を足す方法もあります。引数を付けずに起動した時は、何も表示しません。引数がある間はマルチプレイができません。

ゲーム内では `/profiler` で窓の表示を、`/profiler detail` で処理ごとの内訳を切り替えます。定義のエンティティの数は、`/profiler count` を打った時に数えます。大きい工場では、打った瞬間に一度引っかかります。

## 読み方

- 値は、直近 60 tick の 1 tick あたりの平均 (ms) です。
- 内訳の `x60` は、その間に呼ばれた回数です。

## 測れる範囲

- `script.on_event` と `script.on_nth_tick` で登録した処理の時間です。コマンドと remote の呼び出しは、単独では測りません。
- 処理の中で起きた別の MOD のイベントの時間も、呼んだ側に含まれます。
- 建設ロボットや植物の成長など、本体側の負荷は出ません。MOD あり・なしのベンチマーク比較で調べてください。
- 計時の分だけ、わずかに重くなります。
- 時間の値は Lua から読めないので、並べ替えやグラフはできません。
- Instrument Mode は 1 つの MOD だけが使え、マルチプレイはできません。

## MOD ごとの定義

特定の MOD 向けの項目は、その MOD のリポジトリに 1 ファイルで置き、`-Addon` で渡します。今足せるのは、エンティティの数です。

```lua
return {
  counts = {
    {"Small stations", "agrobot-station-small"},  -- {表示名, エンティティ名}
  },
}
```

## 画像や GIF に載せる

`Capture.ps1` に `-Profile` (と必要なら `-Addon`) を付け、場面の `build` で板を描きます。

```lua
if remote.interfaces["factorio-profiler"] then
  remote.call("factorio-profiler", "draw", {position = {-12, -12}, scale = 1.4, mods = {"agricultural-robotics"}})
end
```

`draw` の項目は `position`、`scale`、`surface`、`mods` (載せる MOD)、`detail` (内訳) です。

出る値は、撮影した PC でのその時の実測です。公開する画像に載せる場合は、条件を添えてください。
