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

