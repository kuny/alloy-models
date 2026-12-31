module capability/delegation

abstract sig Agent {}
one sig Claude, Muse, Codex extends Agent {}

abstract sig Right {}

one sig SendCodex, ReadCodex,
        SendMuse, Delegate extends Right {}

sig Capability {
    rights: some Right
}

one sig Root extends Capability {}

one sig State {
    var holds: Agent -> Capability,
    var parent: Capability -> lone Capability
}

fun live: set Capability {
    Agent.(State.holds)
}

fact RootScope {
    Root.rights =
        SendCodex + ReadCodex + Delegate
}

pred init {
    State.holds = Claude -> Root
    no State.parent
}

pred delegate[
    src, dst: Agent,
    p, child: Capability
] {
    src != dst

    src -> p in State.holds
    Delegate in p.rights

    child not in live
    child.rights in p.rights

    State.holds' =
        State.holds + dst -> child

    State.parent' =
        State.parent + child -> p
}

pred idle {
    State.holds' = State.holds
    State.parent' = State.parent
}

fact Behavior {
    init

    always (
        idle or
        (some src, dst: Agent,
              p, child: Capability |
            delegate[src, dst, p, child])
    )
}

assert NoAmplification {
    always (
        all c: live - Root |
            c.rights in c.(State.parent).rights
    )
}

assert RootBound {
    always (
        live.rights in Root.rights
    )
}

assert DelegationNeedsRight {
    always (
        all c: live - Root |
            Delegate in c.(State.parent).rights
    )
}

run {
    eventually (
        some c: Capability - Root |
            Muse -> c in State.holds
            and c.rights = SendCodex
    )
} for 4 but 6 steps

check NoAmplification for 4 but 6 steps
check RootBound for 4 but 6 steps
check DelegationNeedsRight for 4 but 6 steps
