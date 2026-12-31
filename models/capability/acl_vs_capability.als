module capability/acl_vs_capability

abstract sig Agent {}
one sig Claude extends Agent {}

abstract sig Endpoint {
    acl: set Agent
}

one sig CodexInbox, MuseInbox extends Endpoint {}

abstract sig Capability {
    target: one Endpoint
}

one sig ToCodex, ToMuse extends Capability {}

abstract sig Task {
    actor: one Agent,
    holds: set Capability
}

one sig Review, Broadcast extends Task {}

one sig Request {
    task: one Task,
    destination: one Endpoint,
    presented: lone Capability
}

fact Configuration {
    CodexInbox.acl = Claude
    MuseInbox.acl = Claude

    ToCodex.target = CodexInbox
    ToMuse.target = MuseInbox

    Review.actor = Claude
    Broadcast.actor = Claude

    Review.holds = ToCodex
    Broadcast.holds = ToCodex + ToMuse
}

pred aclAllow {
    Request.task.actor in
        Request.destination.acl
}

pred capabilityAllow {
    some Request.presented

    Request.presented in
        Request.task.holds

    Request.presented.target =
        Request.destination
}

assert ACLBoundary {
    (aclAllow and Request.task = Review)
        implies
    Request.destination = CodexInbox
}

assert CapabilityBoundary {
    (capabilityAllow and Request.task = Review)
        implies
    Request.destination = CodexInbox
}

check ACLBoundary for 3 expect 1
check CapabilityBoundary for 3 expect 0

run {
    Request.task = Review
    Request.destination = CodexInbox
    aclAllow
    capabilityAllow
} for 3 expect 1
