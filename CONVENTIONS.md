# Alloy 6 Coding Conventions

[日本語](CONVENTIONS.ja.md)

## 1. General Guidelines

- Name elements using terms from the domain.
- Use names that describe relationships, constraints, and properties. Keep implementation details out of names.
- Choose names that make the model's intent clear.
- Use the same name for each concept throughout the model.
- Avoid unnecessary abbreviations, prefixes, and suffixes.
- Use English for names by default.

## 2. Directory Structure

### 2.1 Basic Layout

```text
alloy-models/
├── README.md
├── CONVENTIONS.md
├── CONVENTIONS.ja.md
├── Makefile
├── models/
│   ├── booking.als
│   ├── access_control.als
│   ├── state_machine.als
│   └── distributed_lock.als
├── experiments/
│   ├── temporal_logic.als
│   └── deadlock_detection.als
├── docs/
└── results/
```

| Directory | Purpose |
|---|---|
| `models/` | Main models |
| `experiments/` | Design and verification experiments |
| `docs/` | Specifications and design documents |
| `results/` | Verification results and generated artifacts |
| `tests/` | Standalone verification models (as needed) |

### 2.2 Directory Names

Use `snake_case` by default.

```text
access_control/
state_machine/
distributed_system/
agent_security/
```

### 2.3 Large Model Structure

As a model grows, split it into modules by responsibility.

```text
models/
├── booking.als
└── booking/
    ├── domain.als
    ├── constraints.als
    ├── transitions.als
    ├── properties.als
    └── scenarios.als
```

| File | Responsibility |
|---|---|
| `booking.als` | Entry point and verification commands |
| `domain.als` | Signatures and relations |
| `constraints.als` | Model assumptions and constraints |
| `transitions.als` | State transitions |
| `properties.als` | Properties to verify |
| `scenarios.als` | Simulation scenarios |

Keep small models in one file unless splitting them helps.

## 3. Files and Modules

### 3.1 File Names

Use the `.als` extension and name files in `snake_case`.

```text
booking.als
message_queue.als
access_control.als
agent_permissions.als
```

### 3.2 Module Names

Match the module name to the file name and relative path.

```alloy
module booking
```

```alloy
module booking/transitions
```

### 3.3 Imports and Aliases

Use lowercase aliases.

```alloy
open util/ordering[Event] as ord
open util/relation as rel
open booking/domain as domain
```

Organize files with the base directory for import resolution in mind.

## 4. Naming Conventions at a Glance

| Element | Convention | Example |
|---|---|---|
| Directory | snake_case | `access_control` |
| File | snake_case | `access_control.als` |
| Module | snake_case | `access_control` |
| Signature | PascalCase | `UserAccount` |
| Abstract Signature | PascalCase | `Status` |
| Singleton Signature | PascalCase | `Active` |
| Enum | PascalCase | `Permission` |
| Field | camelCase | `assignedRoles` |
| Mutable Field | camelCase | `currentStatus` |
| Fact | PascalCase | `UniqueOwnership` |
| Predicate | camelCase | `canAccess` |
| Function | camelCase | `availableRooms` |
| Assertion | PascalCase | `NoUnauthorizedAccess` |
| Variable | camelCase | `targetUser` |
| Parameter | camelCase | `resource` |
| Command Label | snake_case | `check_access_safety` |

## 5. Signature

Use PascalCase for signatures.

Use singular nouns by default.

```alloy
sig User {}
sig Resource {}
sig Booking {}
sig MessageQueue {}
sig AccessToken {}
```

A signature denotes a set. Name it after what an individual element represents.

Avoid names such as these.

```alloy
sig Users {}
sig user {}
sig UserData {}
```

## 6. Abstract Signature・Singleton・Enum

Use PascalCase for abstract signatures, singleton signatures, and enum values.

```alloy
abstract sig Status {}

one sig Pending extends Status {}
one sig Active extends Status {}
one sig Cancelled extends Status {}
```

Use nouns or adjectives to name states and categories.

```alloy
enum Permission {
  Read,
  Write,
  Execute
}
```

Repeat the type name in each element only when it serves a purpose.

```alloy
// Recommended
one sig Active extends Status {}

// Redundant
one sig ActiveStatus extends Status {}
```

If names collide across categories, add a meaningful qualifier.

## 7. Field・Relation

Use camelCase for fields and relations.

```alloy
sig User {
  assignedRoles: set Role,
  ownedResources: set Resource,
  primaryRole: lone Role
}
```

### 7.1 Singular and Plural Names

| Multiplicity | Default | Example |
|---|---|---|
| `one` | Singular | `owner` |
| `lone` | Singular | `parent` |
| `set` | Plural | `members` |
| `some` | Plural | `permissions` |

```alloy
sig Group {
  owner: one User,
  parent: lone Group,
  members: set User
}
```

You can also use a verb or a name that describes the relation itself.

```alloy
sig Node {
  next: lone Node,
  dependsOn: set Node,
  connectedTo: set Node
}
```

### 7.2 Mutable Field

Follow the same naming rules for mutable fields.

```alloy
sig Agent {
  var status: one Status,
  var permissions: set Permission
}
```

The keyword `var` indicates mutability, so leave `mutable` and `var` out of field names.

## 8. Fact

Use PascalCase for facts.

Choose names that describe the model's assumptions or constraints.

```alloy
fact UniqueOwnership {
  all r: Resource |
    lone r.~ownedResources
}
```

Recommended names

```text
InitialState
TransitionRules
UniqueOwnership
ValidPermissions
StructuralConstraints
NoCircularDependency
```

Names to avoid

```text
Fact1
Constraint2
Rule3
CheckOwner
```

Facts impose constraints on the model. Assertions state properties to verify.

## 9. Predicate

Use camelCase for predicates.

Choose a name that describes the state, condition, or action the predicate represents.

### 9.1 States and Conditions

```alloy
pred isActive[b: Booking] {
  b.status = Active
}
```

Suggested prefixes

| Prefix | Meaning | Example |
|---|---|---|
| `is` | State or property | `isActive` |
| `has` | Possession or existence | `hasPermission` |
| `can` | Ability to perform an action | `canAccess` |
| `allows` | Permission | `allowsExecution` |
| `requires` | Prerequisite | `requiresApproval` |

These prefixes are optional. Choose a name that reads naturally.

### 9.2 State Transitions

Use verbs for predicates that describe state transitions.

```alloy
pred cancel[b: Booking] {
  b.status = Active
  b.status' = Cancelled
  all other: Booking - b |
    other.status' = other.status
}
```

Examples

```text
createBooking
cancelBooking
grantPermission
revokePermission
sendMessage
receiveMessage
acquireLock
releaseLock
```

### 9.3 Special-Purpose Predicates

Use short, conventional names for predicates that describe the overall behavior of the model.

```text
init
step
stutter
behavior
invariant
```

## 10. Function

Use camelCase for functions.

Name functions after the set, relation, or value they return.

```alloy
fun activeBookings: set Booking {
  { b: Booking | b.status = Active }
}
```

```alloy
fun resourcesOf[u: User]: set Resource {
  u.ownedResources
}
```

Recommended names

```text
activeUsers
availableRooms
resourcesOf
effectivePermissions
reachableNodes
pendingMessages
```

Alloy functions describe values, so omit redundant `get` prefixes.

```text
getActiveUsers  → activeUsers
getPermissions  → permissionsOf
getOwner        → ownerOf
```

## 11. Assertion

Use PascalCase for assertions.

Use a declarative name that states the property to verify.

```alloy
assert CancelledBookingStaysCancelled {
  always (
    all b: Booking |
      b.status = Cancelled implies
        b.status' = Cancelled
  )
}
```

### 11.1 Safety Property

Describe what must never happen or what must always hold.

```text
NoDoubleBooking
NoUnauthorizedAccess
NoCircularDependency
MutualExclusion
ResourceOwnershipIsUnique
CancelledBookingStaysCancelled
```

### 11.2 Liveness Property

Describe what must eventually hold.

```text
EveryRequestEventuallyCompletes
PendingMessageEventuallyDelivered
AcquiredLockEventuallyReleased
```

### 11.3 Naming Principles

Name each assertion after the property it verifies. Leave the verification method out of the name.

```text
// Recommended
NoDoubleBooking
EveryRequestEventuallyCompletes

// Avoid
TestBooking
CheckRequest
Assert1
```

## 12. Variable・Parameter

Use camelCase for variables and parameters.

```alloy
pred canAccess[user: User, resource: Resource] {
  resource in user.ownedResources
}
```

Short names are fine when the scope is narrow and the type or meaning is clear.

```alloy
all u: User |
  some u.assignedRoles
```

Common short names

| Type | Variable Name |
|---|---|
| `User` | `u` |
| `Resource` | `r` |
| `Booking` | `b` |
| `Message` | `m` |
| `Event` | `e` |
| `State` | `s` |
| `Node` | `n` |
| `Permission` | `p` |
| `Agent` | `a` |

When several variables have the same type, name them according to their roles.

```alloy
all disj source, target: Node |
  source not in target.^next
```

## 13. Temporal Logic

In Alloy 6 temporal logic, the prime operator `'` distinguishes the next-state value from the current-state value.

```alloy
b.status = Active
b.status' = Cancelled
```

### 13.1 Current and Next States

In general, use the prime operator to refer to the next state of a field.

```alloy
// Recommended
var status: one Status
```

```alloy
// Avoid in temporal models
currentStatus: one Status,
nextStatus: one Status
```

Separate fields are appropriate when the domain tracks both a current state and a planned state.

### 13.2 Initial State

```alloy
pred init {
  all b: Booking |
    b.status = Active
}
```

### 13.3 State Transitions

```alloy
pred step {
  (some b: Booking | cancel[b])
  or stutter
}
```

### 13.4 Stuttering

Use `stutter` for a transition that leaves the state unchanged.

```alloy
pred stutter {
  status' = status
}
```

If there are several mutable fields, specify that each stays unchanged.

### 13.5 Overall Model Behavior

```alloy
fact Behavior {
  init
  always step
}
```

## 14. Run・Check Command

Use snake_case for explicit command labels.

### 14.1 Run

Use `run` to check whether an instance exists or to explore a scenario.

```alloy
run_cancel_scenario: run {
  eventually (
    some b: Booking |
      b.status = Cancelled
  )
} for 5
```

### 14.2 Check

Use a name that identifies the property being checked.

```alloy
check_cancelled_stays_cancelled:
  check CancelledBookingStaysCancelled for 5
```

For small models, you can omit the label.

```alloy
check CancelledBookingStaysCancelled for 5
```

### 14.3 Scope

Specify the scope as needed.

```alloy
check CancelledBookingStaysCancelled
  for 5 but 1..10 steps
```

When recording verification results, also record the scope and the number of time steps used.

## 15. Naming Invariants

Name an invariant predicate after the condition that must hold.

```alloy
pred uniqueOwnership {
  all r: Resource |
    lone r.~ownedResources
}
```

Name the assertion that verifies the invariant after the property it states.

```alloy
assert OwnershipInvariantHolds {
  always uniqueOwnership
}
```

Each construct serves a different purpose.

| Construct | Role |
|---|---|
| `fact` | Imposes a constraint as a model assumption |
| `pred` | Defines a reusable condition |
| `assert` | States a property that should follow from the model |
| `run` | Searches for an instance that satisfies a condition |
| `check` | Searches for a counterexample to an assertion |

Use facts for assumptions. Adding a property you want to verify as a fact can make the check trivial.

## 16. Comments

Use `//` or `/* ... */` for comments.

Use comments to explain design intent and the reasons for constraints. Avoid repeating what the code already says.

```alloy
// Cancelled bookings must never be reactivated.
assert CancelledBookingStaysCancelled {
  always (
    all b: Booking |
      b.status = Cancelled implies
        b.status' = Cancelled
  )
}
```

Document important assumptions in the model.

```alloy
// Assumption:
// Bookings cannot be created or deleted during a trace.
```

## 17. Code Order

Use the following order by default.

1. Module
2. Import
3. Signature / Enum
4. Function
5. Predicate
6. Fact
7. Assertion
8. Run / Check

This convention makes models easier to read. Alloy allows other orders.

## 18. Example Model

```alloy
module booking

// Domain

sig Room {}
sig Slot {}

abstract sig Status {}
one sig Active, Cancelled extends Status {}

sig Booking {
  room: one Room,
  slot: one Slot,
  var status: one Status
}

// Functions

fun activeBookings: set Booking {
  { b: Booking | b.status = Active }
}

// Predicates

pred init {
  all b: Booking |
    b.status = Active

  no disj b1, b2: Booking |
    b1.room = b2.room and
    b1.slot = b2.slot
}

pred cancel[b: Booking] {
  b.status = Active
  b.status' = Cancelled

  all other: Booking - b |
    other.status' = other.status
}

pred stutter {
  status' = status
}

pred step {
  (some b: Booking | cancel[b])
  or stutter
}

// Facts

fact Behavior {
  init
  always step
}

// Assertions

assert NoDoubleBooking {
  always (
    no disj b1, b2: activeBookings |
      b1.room = b2.room and
      b1.slot = b2.slot
  )
}

assert CancelledBookingStaysCancelled {
  always (
    all b: Booking |
      b.status = Cancelled implies
        b.status' = Cancelled
  )
}

// Commands

run_cancel_scenario: run {
  eventually (
    some b: Booking |
      b.status = Cancelled
  )
} for 5 but 1..10 steps

check NoDoubleBooking
  for 5 but 1..10 steps

check CancelledBookingStaysCancelled
  for 5 but 1..10 steps
```

## 19. Design Principles

- Signatures represent concepts.
- Fields represent relations.
- Functions represent derived values.
- Predicates express conditions and behavior.
- Facts express assumptions.
- Assertions state the properties the model should guarantee.
- Run commands explore possible instances.
- Check commands search for counterexamples.

Use names to make the model's meaning clear.

## 20. References

- [Alloy 6 Official Website](https://alloytools.org/)
- [Alloy Language Specification](https://alloytools.org/spec.html)
- [Alloy Documentation](https://alloy.readthedocs.io/en/latest/)
- [Formal Software Design with Alloy 6](https://haslab.github.io/formal-software-design/)
