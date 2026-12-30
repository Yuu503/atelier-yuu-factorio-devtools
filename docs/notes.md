# 撮影の知見

> 作成日: 2026-12-30 JST
> 更新日: 2026-12-30 JST
> 作成者: Claude Code

- 画面なし (`--benchmark`) では `game.take_screenshot` は画像を書き出さない。流れの確認には使える。
- コマ撮りはゲームの tick に合わせるので、PC の速さに GIF の速さが左右されない。
- 植物の育ちは `LuaEntity.tick_grown` を近い値にすると早回しできる。MOD 側で予定を持つ場合は、知らせる口が要る。
- freeplay の開始の演出と墜落地点は、`freeplay` の remote interface で止める。作業者は god の操作にして消す。
- 動く画像は、WebP (`-Out` を `.webp` にする) の方が GIF より小さい。
- Steam 版は直接起動すると Steam 経由で起動し直し、引数が渡らないことがある。起動する子プロセスに `SteamAppId` を渡すと防げる。
- GIF の色は、全コマの見本から 1 組を作る。コマごとに作ると床がちらつく。
