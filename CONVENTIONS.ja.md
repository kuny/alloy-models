# Alloy 6 Coding Conventions

[English](CONVENTIONS.md)

## 1. 基本方針

- ドメインの概念をそのまま名前にする。
- 実装方法ではなく、関係・制約・性質を表現する。
- 名前からモデルの意図を理解できるようにする。
- 同じ概念にはモデル全体で同じ名前を使用する。
- 不必要な略語、接頭辞、接尾辞を避ける。
- 命名には原則として英語を使用する。

## 2. ディレクトリ構造

### 2.1 基本構造

```text
alloy-models/
├── README.md
├── CONVENTIONS.md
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

| ディレクトリ | 用途 |
|---|---|
| `models/` | モデル本体 |
| `experiments/` | 設計実験・検証実験 |
| `docs/` | 仕様・設計資料 |
| `results/` | 検証結果・生成物 |
| `tests/` | 独立した検証用モデル（必要に応じて） |

### 2.2 ディレクトリの命名

原則として `snake_case` を使用する。

```text
access_control/
state_machine/
distributed_system/
agent_security/
```

### 2.3 大規模モデルの構造

モデルが大きくなった場合は、責務ごとにモジュールを分割する。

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

| ファイル | 責務 |
|---|---|
| `booking.als` | エントリーポイント・検証コマンド |
| `domain.als` | シグネチャ・関係 |
| `constraints.als` | モデルの前提条件・制約 |
| `transitions.als` | 状態遷移 |
| `properties.als` | 検証対象の性質 |
| `scenarios.als` | シミュレーションシナリオ |

小規模モデルでは無理にファイルを分割しない。

## 3. ファイルとモジュール

### 3.1 ファイル名

拡張子は `.als` とし、ファイル名には `snake_case` を使用する。

```text
booking.als
message_queue.als
access_control.als
agent_permissions.als
```

### 3.2 モジュール名

モジュール名はファイル名およびモジュールの相対パスと一致させる。

```alloy
module booking
```

```alloy
module booking/transitions
```

### 3.3 インポートとエイリアス

エイリアスには小文字を使用する。

```alloy
open util/ordering[Event] as ord
open util/relation as rel
open booking/domain as domain
```

インポート解決の起点となるディレクトリを意識して構成する。

## 4. 命名規則一覧

| 対象 | 命名規則 | 例 |
|---|---|---|
| ディレクトリ | snake_case | `access_control` |
| ファイル | snake_case | `access_control.als` |
| モジュール | snake_case | `access_control` |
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

シグネチャには PascalCase を使用する。

原則として単数形の名詞とする。

```alloy
sig User {}
sig Resource {}
sig Booking {}
sig MessageQueue {}
sig AccessToken {}
```

シグネチャは集合を表すが、名前はその集合に属する要素の概念を表現する。

避ける例：

```alloy
sig Users {}
sig user {}
sig UserData {}
```

## 6. Abstract Signature・Singleton・Enum

抽象シグネチャ、単一要素のシグネチャ、列挙値にも PascalCase を使用する。

```alloy
abstract sig Status {}

one sig Pending extends Status {}
one sig Active extends Status {}
one sig Cancelled extends Status {}
```

状態や分類を表す名前には、名詞または形容詞を使用する。

```alloy
enum Permission {
  Read,
  Write,
  Execute
}
```

特別な理由がなければ、型名を各要素に繰り返さない。

```alloy
// Recommended
one sig Active extends Status {}

// Redundant
one sig ActiveStatus extends Status {}
```

ただし、異なる分類間で名前が衝突する場合は、意味のある修飾語を追加する。

## 7. Field・Relation

フィールドおよび関係には camelCase を使用する。

```alloy
sig User {
  assignedRoles: set Role,
  ownedResources: set Resource,
  primaryRole: lone Role
}
```

### 7.1 単数形と複数形

| Multiplicity | 原則 | 例 |
|---|---|---|
| `one` | 単数形 | `owner` |
| `lone` | 単数形 | `parent` |
| `set` | 複数形 | `members` |
| `some` | 複数形 | `permissions` |

```alloy
sig Group {
  owner: one User,
  parent: lone Group,
  members: set User
}
```

ただし、関係そのものを表す場合は、動詞や関係名を使用してもよい。

```alloy
sig Node {
  next: lone Node,
  dependsOn: set Node,
  connectedTo: set Node
}
```

### 7.2 Mutable Field

可変フィールドにも通常のフィールドと同じ命名規則を適用する。

```alloy
sig Agent {
  var status: one Status,
  var permissions: set Permission
}
```

可変であることは `var` が表現するため、名前に `mutable` や `var` を付ける必要はない。

## 8. Fact

Fact には PascalCase を使用する。

モデルの前提条件や制約の意味を表現する。

```alloy
fact UniqueOwnership {
  all r: Resource |
    lone r.~ownedResources
}
```

推奨する名前：

```text
InitialState
TransitionRules
UniqueOwnership
ValidPermissions
StructuralConstraints
NoCircularDependency
```

避ける名前：

```text
Fact1
Constraint2
Rule3
CheckOwner
```

Fact はモデルに課す制約であり、検証対象の Assertion とは区別する。

## 9. Predicate

Predicate には camelCase を使用する。

述語の役割に応じて、状態・条件・操作を表す名前を付ける。

### 9.1 状態・条件

```alloy
pred isActive[b: Booking] {
  b.status = Active
}
```

推奨する接頭辞：

| 接頭辞 | 意味 | 例 |
|---|---|---|
| `is` | 状態・性質 | `isActive` |
| `has` | 所有・存在 | `hasPermission` |
| `can` | 操作の実行可能性 | `canAccess` |
| `allows` | 許可 | `allowsExecution` |
| `requires` | 必要条件 | `requiresApproval` |

これらの接頭辞は必須ではない。自然な述語名を優先する。

### 9.2 状態遷移

状態遷移を表す Predicate には動詞を使用する。

```alloy
pred cancel[b: Booking] {
  b.status = Active
  b.status' = Cancelled
  all other: Booking - b |
    other.status' = other.status
}
```

例：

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

### 9.3 特殊な Predicate

モデル全体の振る舞いに関する述語には、一般的な短い名前を使用する。

```text
init
step
stutter
behavior
invariant
```

## 10. Function

Function には camelCase を使用する。

Function が返す集合、関係、値の意味を名前にする。

```alloy
fun activeBookings: set Booking {
  { b: Booking | b.status = Active }
}
```

```alloy
fun resourcesOf[u: User]: set Re[118;1:3usource {
  u.ownedResources
}
```

推奨する名前：

```text
activeUsers
availableRooms
resourcesOf
effectivePermissions
reachableNodes
pendingMessages
```

命令的な操作ではないため、不要な `get` 接頭辞は避ける。

```text
getActiveUsers  → activeUsers
getPermissions  → permissionsOf
getOwner        → ownerOf
```

## 11. Assertion

Assertion には PascalCase を使用する。

検証する性質を、宣言的な名前で表現する。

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

起こってはならないこと、常に成立すべき性質を表現する。

```text
NoDoubleBooking
NoUnauthorizedAccess
NoCircularDependency
MutualExclusion
ResourceOwnershipIsUnique
CancelledBookingStaysCancelled
```

### 11.2 Liveness Property

将来的に成立すべき性質を表現する。

```text
EveryRequestEventuallyCompletes
PendingMessageEventuallyDelivered
AcquiredLockEventuallyReleased
```

### 11.3 命名の原則

検証方法ではなく、検証する性質を名前にする。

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

変数と引数には camelCase を使用する。

```alloy
pred canAccess[user: User, resource: Resource] {
  resource in user.ownedResources
}
```

スコープが狭く、型や意味が明確な場合は短い名前を使用してよい。

```alloy
all u: User |
  some u.assignedRoles
```

一般的な短縮名：

| 型 | 変数名 |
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

複数の同じ型を扱う場合は、役割に応じた名前を使用する。

```alloy
all disj source, target: Node |
  source not in target.^next
```

## 13. Temporal Logic

Alloy 6 の時間論理では、現在状態と次状態をプライム演算子 `'` で区別する。

```alloy
b.status = Active
b.status' = Cancelled
```

### 13.1 現在状態と次状態

原則として、次状態のためだけに別のフィールドを定義しない。

```alloy
// Recommended
var status: one Status
```

```alloy
// Avoid in temporal models
currentStatus: one Status,
nextStatus: one Status
```

実際に現在状態と予定状態の両方を保持するドメインであれば、別フィールドとして定義してよい。

### 13.2 初期状態

```alloy
pred init {
  all b: Booking |
    b.status = Active
}
```

### 13.3 状態遷移

```alloy
pred step {
  (some b: Booking | cancel[b])
  or stutter
}
```

### 13.4 Stuttering

状態が変化しない遷移は `stutter` とする。

```alloy
pred stutter {
  status' = status
}
```

可変フィールドが複数存在する場合は、それぞれについて非変更条件を記述する。

### 13.5 モデル全体の振る舞い

```alloy
fact Behavior {
  init
  always step
}
```

## 14. Run・Check Command

コマンドに明示的なラベルを付ける場合は snake_case を使用する。

### 14.1 Run

存在確認やシナリオの探索を表現する。

```alloy
run_cancel_scenario: run {
  eventually (
    some b: Booking |
      b.status = Cancelled
  )
} for 5
```

### 14.2 Check

検証対象を識別できる名前を使用する。

```alloy
check_cancelled_stays_cancelled:
  check CancelledBookingStaysCancelled for 5
```

小規模モデルではラベルを省略してよい。

```alloy
check CancelledBookingStaysCancelled for 5
```

### 14.3 Scope

スコープは必要に応じて明示する。

```alloy
check CancelledBookingStaysCancelled
  for 5 but 1..10 steps
```

検証結果を記録する場合は、使用したスコープや時間ステップ数も記録する。

## 15. Invariant の命名

不変条件を表す Predicate は、成立すべき条件を名前にする。

```alloy
pred uniqueOwnership {
  all r: Resource |
    lone r.~ownedResources
}
```

その不変条件を検証する Assertion は、性質として命名する。

```alloy
assert OwnershipInvariantHolds {
  always uniqueOwnership
}
```

以下の役割を混同しない。

| 要素 | 役割 |
|---|---|
| `fact` | モデルの前提として課す制約 |
| `pred` | 再利用可能な条件 |
| `assert` | モデルから導かれるべき性質 |
| `run` | 条件を満たすインスタンスの探索 |
| `check` | Assertion の反例探索 |

検証したい性質を安易に Fact として定義しない。検証対象を前提に含めることで、自明な検証になる可能性がある。

## 16. コメント

コメントには `//` または `/* ... */` を使用する。

コードの内容を繰り返すのではなく、設計意図や制約の理由を記述する。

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

モデルに含まれる重要な仮定も明記する。

```alloy
// Assumption:
// Bookings cannot be created or deleted during a trace.
```

## 17. コードの配置順序

原則として以下の順序で記述する。

1. Module
2. Import
3. Signature / Enum
4. Function
5. Predicate
6. Fact
7. Assertion
8. Run / Check

Alloy の言語仕様による強制ではなく、モデルを読みやすくするための規約とする。

## 18. サンプルモデル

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

## 19. 設計原則

- Signature は概念を表現する。
- Field は関係を表現する。
- Function は導出された値を表現する。
- Predicate は条件や振る舞いを表現する。
- Fact は前提条件を表現する。
- Assertion は保証したい性質を表現する。
- Run は可能性を探索する。
- Check は反例を探索する。

命名はコードの装飾ではなく、モデルの意味を明確にするために行う。

## 20. References

- [Alloy 6 Official Website](https://alloytools.org/)
- [Alloy Language Specification](https://alloytools.org/spec.html)
- [Alloy Documentation](https://alloy.readthedocs.io/en/latest/)
- [Formal Software Design with Alloy 6](https://haslab.github.io/formal-software-design/)


