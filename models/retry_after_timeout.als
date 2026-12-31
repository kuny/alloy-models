module retry_after_timeout

sig Job {
  var phase: one Phase
}

abstract sig Phase {}
one sig Ready, Running, Done extends Phase {}

pred start[j: Job] {
  phase[j] = Ready
  phase' = phase ++ (j -> Running)
}

pred timeout[j: Job] {
  phase[j] = Running
  phase' = phase ++ (j -> Ready)
}

pred complete[j: Job] {
  phase[j] = Running
  phase' = phase ++ (j -> Done)
}

fact Behavior {
  phase = Job -> Ready
  always (
    phase' = phase
    or (some j: Job | start[j])
    or (some j: Job | timeout[j])
    or (some j: Job | complete[j])
  )
}

assert DoneStaysDone {
  always all j: Job |
    phase[j] = Done implies after phase[j] = Done
}

check DoneStaysDone for 3 but 6 steps

run {
  some j: Job |
    start[j]
    and after timeout[j]
    and after after start[j]
    and after after after complete[j]
} for 2 but 6 steps
