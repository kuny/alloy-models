// 実験：使い捨てトークンは使用後に復活しないか

// 目的 招待リンクや一回限りの操作トークンを題材に、状態遷移と終端状態の不変条件をモデル化します。
// 設計上の問いは「使用済み・失効済みのトークンが、後の遷移で再び有効にならないことを保証できるか」です。

// モデルの仕様
// - トークンは Dormant（未発行）、Ready（有効）、Spent（使用済み）、Revoked（失効）のいずれか。
// - 発行で Dormant → Ready、使用で Ready → Spent、失効で Ready → Revoked に遷移する。
// - Spent と Revoked は終端状態で、以後変化しない。
// - トークンの所有者は発行時に決まり、モデル内では変化しない。

module one_time_token

abstract sig TokenState {}
one sig Dormant, Ready, Spent, Revoked extends TokenState {}

sig Principal {}
sig Token {
  owner: one Principal,
  var state: one TokenState
}

pred init {
  all t: Token | t.state = Dormant
}

pred issue[t: Token] {
  t.state = Dormant
  t.state' = Ready
  all u: Token - t | u.state' = u.state
}

pred consume[t: Token] {
  t.state = Ready
  t.state' = Spent
  all u: Token - t | u.state' = u.state
}

pred revoke[t: Token] {
  t.state = Ready
  t.state' = Revoked
  all u: Token - t | u.state' = u.state
}

pred stutter {
  all t: Token | t.state' = t.state
}

pred step {
  (some t: Token | issue[t])
  or (some t: Token | consume[t])
  or (some t: Token | revoke[t])
  or stutter
}

fact Traces {
  init
  always step
}

assert TerminalStatesPersist {
  always all t: Token |
    (t.state = Spent implies after t.state = Spent)
    and
    (t.state = Revoked implies after t.state = Revoked)
}

run {} for 5 expect 1
check TerminalStatesPersist for 3 but 5 steps expect 0
run { eventually (some t: Token | t.state = Spent) }
  for 3 but 5 steps expect 1
run { eventually (some t: Token | t.state = Revoked) }
  for 3 but 5 steps expect 1

