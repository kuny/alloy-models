module capability/basics

abstract sig Agent {
    // 主体が保持するケイパビリティの集合
    holds: set Capability
}

one sig Claude, Muse extends Agent {}

abstract sig Resource {}
one sig CodexInbox, MuseInbox extends Resource {}

abstract sig Operation {}
one sig Send, Read extends Operation {}

abstract sig Capability {
    // ケイパビリティが指定する対象と許可された操作
    resource: one Resource,
    rights: some Operation
}

one sig SendToCodex extends Capability {}

abstract sig Decision {}
one sig Allow, Deny extends Decision {}

one sig Attempt {
    actor: one Agent,
    destination: one Resource,
    operation: one Operation,
    presented: lone Capability,
    result: one Decision
}

fact InitialAuthority {
    Claude.holds = SendToCodex
    no Muse.holds

    SendToCodex.resource = CodexInbox
    SendToCodex.rights = Send
}

pred canInvoke {
    some Attempt.presented

    Attempt.presented in Attempt.actor.holds

    Attempt.destination =
        Attempt.presented.resource

    Attempt.operation in Attempt.presented.rights
}

fact Authorization {
    canInvoke iff (Attempt.result = Allow)
}

assert OnlyGrantedAction {
    Attempt.result = Allow implies (
        Attempt.actor = Claude
        and Attempt.destination = CodexInbox
        and Attempt.operation = Send
    )
}

run {
    Attempt.result = Allow
} for 3 expect 1

run {
    Attempt.actor = Muse
    Attempt.destination = CodexInbox
    Attempt.operation = Send
    no Attempt.presented
    Attempt.result = Deny
} for 3 expect 1

check OnlyGrantedAction for 3 expect 0
