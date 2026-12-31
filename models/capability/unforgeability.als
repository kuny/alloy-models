module capability/unforgeability

abstract sig Agent {
    slots: Handle -> lone Capability
}

one sig Claude, Muse extends Agent {}

abstract sig Handle {}
one sig H3, H4 extends Handle {}

abstract sig Endpoint {}
one sig CodexInbox, ClaudeInbox
    extends Endpoint {}

abstract sig Capability {
    target: one Endpoint
}

one sig ToCodex, ToClaude
    extends Capability {}

fact Configuration {
    ToCodex.target = CodexInbox
    ToClaude.target = ClaudeInbox

    Claude.slots =
        H3 -> ToCodex
        + H4 -> ToCodex

    Muse.slots =
        H3 -> ToClaude
}

fun resolve[
    a: Agent,
    h: Handle
]: set Capability {
    h.(a.slots)
}

assert SlotIsolation {
    all h: Handle |
        ToCodex not in resolve[Muse, h]
        and
        ToClaude not in resolve[Claude, h]
}

assert ResolutionIsUnique {
    all a: Agent, h: Handle |
        lone resolve[a, h]
}

assert MissingSlotFails {
    no resolve[Muse, H4]
}

run {
    resolve[Claude, H3] = ToCodex
    resolve[Muse, H3] = ToClaude
    no resolve[Muse, H4]
} for 3

check SlotIsolation for 3
check ResolutionIsUnique for 3
check MissingSlotFails for 3
