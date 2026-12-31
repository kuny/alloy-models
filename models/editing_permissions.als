module editing_permissions

sig User {}

sig Doc {
  var editors: set User
}

pred acquire[d: Doc, u: User] {
  no d.editors
  editors' = editors ++ (d -> u)
}

pred release[d: Doc] {
  some d.editors
  editors' = editors - (d -> User)
}

pred handoff[d: Doc, u: User] {
  one d.editors
  u not in d.editors
  editors' = editors ++ (d -> u)
}

fact Behavior {
  no editors
  always (
    editors' = editors
    or (some d: Doc, u: User | acquire[d, u])
    or (some d: Doc | release[d])
    or (some d: Doc, u: User | handoff[d, u])
  )
}

assert ExclusiveEditing {
  always all d: Doc | lone d.editors
}

check ExclusiveEditing for 3 but 6 steps

run {
  some d: Doc, disj u, v: User |
    acquire[d, u] and after handoff[d, v]
} for 3 but 6 steps
