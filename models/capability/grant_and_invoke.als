module capability/grant_and_invoke

abstract sig Principal {}

one sig Admin extends Principal {}

abstract sig Agent extends Principal {}
one sig Claude, Muse extends Agent {}

abstract sig Capability {}

one sig SendToCodex, SendToMuse
    extends Capability {}

one sig State {
    var issued: Principal -> Agent -> Capability,
    var used: Agent -> Capability
}

fun held: Agent -> Capability {
    Principal.(State.issued)
}

pred init {
    no State.issued
    no State.used
}

pred grant[
    p: Principal,
    a: Agent,
    c: Capability
] {
    p = Admin
    a -> c not in held

    State.issued' =
        State.issued + p -> a -> c

    State.used' = State.used
}

pred invoke[a: Agent, c: Capability] {
    a -> c in held

    State.issued' = State.issued

    State.used' =
        State.used + a -> c
}

pred idle {
    State.issued' = State.issued
    State.used' = State.used
}

fact Behavior {
    init

    always (
        (some p: Principal, a: Agent,
              c: Capability | grant[p, a, c])
        or
        (some a: Agent, c: Capability |
            invoke[a, c])
        or idle
    )
}

assert OnlyAdminIssues {
    always (no Agent.(State.issued))
}

assert NoUseWithoutGrant {
    always (
        (State.used' - State.used)
            in Admin.(State.issued)
    )
}

run {
    eventually (
        Claude -> SendToCodex in State.used
    )
} for 3 but 5 steps

check OnlyAdminIssues
    for 3 but 5 steps

check NoUseWithoutGrant
    for 3 but 5 steps
