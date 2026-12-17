// 実験：会議室予約で、キャンセル済み予約を履歴に残す

// 目的 同じ部屋・同じ時間帯への予約の重なりを禁止しつつ、キャンセルした予約を記録として残すモデルを作ります。
// 設計上の問いは、「現在有効な予約」と「予約の履歴」をどう区別するかです。

// モデルの仕様と不変条件
// - 部屋と時間帯は固定の集合です。
// - 予約は部屋と時間帯をそれぞれ1つ持ちます。
// - 予約状態は Active または Cancelled です。
// - 状態は時間とともに変わりますが、予約自体は消えません。
// - 不変条件: どの状態でも、同じ部屋・同じ時間帯を占める有効予約は高々1件です。

module booking

// 部屋
sig Room {}

// スロット
sig Slot {}

// 予約状態
abstract sig Status {}
one sig Pending, Active, Cancelled extends Status {}

sig Booking {
  room: one Room,
  slot: one Slot,
  var status: one Status
}

fact InitialState {
  all b: Booking | b.status = Pending
}

fact NoOverlappingActiveBookings {
  always {
    all disj b1, b2: Booking |
      (b1.status = Active and b2.status = Active)
      implies (b1.room != b2.room or b1.slot != b2.slot)
  }
}

pred activate[b: Booking] {
  b.status = Pending
  no other: Booking |
    other != b and
    other.status = Active and
    other.room = b.room and
    other.slot = b.slot
  status' = status ++ (b -> Active)
}

pred cancel[b: Booking] {
  b.status = Active
  status' = status ++ (b -> Cancelled)
}

fact Transitions {
  always {
    (some b: Booking | activate[b])
    or (some b: Booking | cancel[b])
    or status' = status
  }
}

assert CancelledBookingStaysCancelled {
  always all b: Booking |
    b.status = Cancelled implies b.status' = Cancelled
}

run {
  eventually {	// `eventually` 現在か、その先のどこかの状態で P が成り立つ
    some disj b1, b2: Booking |
      b1.room = b2.room and
      b1.slot = b2.slot and
      b1.status = Cancelled and
      b2.status = Active
  }
} for 3 but 4 steps expect 1

check CancelledBookingStaysCancelled for 3 but 4 steps expect 0
