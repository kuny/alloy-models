# タートル坊や倉庫番：Alloyモデル（2026-12-17）

「Alloyとかソルバ作ろうかと思っていた」ところへ、先に最小モデルを書いて
Analyzer にかけたもの。先に渡した BFS 検査器（`sokoban_check.py`）と対になる。

## 中身

- `models/sokoban.als` — Alloy 6 モデル。命名は CONVENTIONS.ja.md の
  機械判定できる部分（ファイル名・モジュール名・命名・コマンドラベル）に適合済み
- `out/manifest.txt` — 実行結果の記録

## モデルの形

盤面は壁の内側だけを `Cell` とする 3 x 2 の部屋。壁は
「その方向に Cell が存在しないこと」で表す。

```
A B C
D E F
```

- `move`: 隣の空き Cell へ坊やが移動する
- `push`: 坊や -> 箱 -> その先が一直線のときだけ箱が動く。
  その先に Cell が無い方向への押しは、禁止文ではなく遷移の不在で守られる
- 解ける面: 坊や A、箱 E、ゴール F（D へ回り込んで東へ押す）
- 解けない面: 坊や E、箱 A（隅）、ゴール F

内部の壁を増やす場合は `walls` を足し、`move` / `push` の行き先から除く。
面を増やす場合は `init...` を足し、コマンドを1つ足す。

## 実行結果（2026-12-17、Alloy 6.2.0）

4コマンドすべて `expect` と一致。

- `solvable_level`: SAT（解のトレースが返る）
- `corner_level`: UNSAT（10ステップ以内にゴールへ到達しない）
- `player_never_overlaps_box`: 反例なし（10ステップ）
- `box_count_preserved`: 反例なし（10ステップ）

規約チェック（`check_conventions.py`）も違反なし。

