module sokoban

/*
  タートル坊や倉庫番を Alloy で判定する最小モデル。

  盤面は壁の内側だけを Cell とする 3 x 2 の部屋。
  壁は「その方向に Cell が存在しないこと」で表す。
  内部の壁を増やす場合は walls を足し、move / push の行き先から除く。

    A B C
    D E F

  解ける面: 坊や A、箱 E、ゴール F（D へ回り込んで東へ押す）
  解けない面: 坊や E、箱 A（隅）、ゴール F
*/

abstract sig Cell {
  east: lone Cell,
  south: lone Cell
}

one sig A, B, C, D, E, F extends Cell {}

one sig Board {
  goals: set Cell,
  var player: one Cell,
  var boxes: set Cell
}

fact Layout {
  east = A -> B + B -> C + D -> E + E -> F
  south = A -> D + B -> E + C -> F
}

fun neighbors: Cell -> Cell {
  east + ~east + south + ~south
}

pred move {
  some dest: Board.player.neighbors - Board.boxes {
    Board.player' = dest
    Board.boxes' = Board.boxes
  }
}

pred push {
  some box: Board.boxes, beyond: Cell {
    // 坊や -> 箱 -> その先 が一直線であること。
    // その先に Cell が無い方向（壁際・隅）への押しは遷移自体が存在しない。
    (box = Board.player.east and beyond = box.east)
      or (box = Board.player.~east and beyond = box.~east)
      or (box = Board.player.south and beyond = box.south)
      or (box = Board.player.~south and beyond = box.~south)
    beyond not in Board.boxes
    Board.player' = box
    Board.boxes' = Board.boxes - box + beyond
  }
}

fact Transitions {
  always (move or push)
}

pred solved {
  some Board.boxes
  Board.boxes in Board.goals
}

pred initSolvable {
  Board.player = A
  Board.boxes = E
  Board.goals = F
}

pred initCorner {
  Board.player = E
  Board.boxes = A
  Board.goals = F
}

assert PlayerNeverOverlapsBox {
  initSolvable implies always (Board.player not in Board.boxes)
}

assert BoxCountPreserved {
  initSolvable implies always (#Board.boxes = 1)
}

// 解ける面は解のトレースが返る。
solvable_level: run {
  initSolvable
  eventually solved
} for 6 Cell, 6 steps expect 1

// 隅の箱は、探索したステップ数の中ではゴールへ到達しない。
// Alloy は有界探索なので、これは「絶対に解けない」証明ではない。
// 絶対の判定は BFS 検査器（sokoban_check.py）の担当。
corner_level: run {
  initCorner
  eventually solved
} for 6 Cell, 10 steps expect 0

player_never_overlaps_box: check PlayerNeverOverlapsBox
  for 6 Cell, 10 steps expect 0

box_count_preserved: check BoxCountPreserved
  for 6 Cell, 10 steps expect 0
