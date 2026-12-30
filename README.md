# set

Use this package when you need a hash set of unique members, including ~Copyable members, and only ask whether a member is present, add or remove it, or visit every member.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/set", branch: "main")`
- `.product(name: "Set", package: "set")`
- `.product(name: "Set Ordered", package: "set")`
- `.product(name: "Set Persistent", package: "set")`, which needs `traits: ["Persistent"]` on the `.package` line
- `.product(name: "Set Algebra", package: "set")`, which needs `traits: ["Algebra"]` on the `.package` line
- `.product(name: "Set Algebra Test Support", package: "set")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Set` (library)
- `Set Ordered` (library)
- `Set Persistent` (library)
- `Set Algebra` (library)
- `Set Algebra Test Support` (library)

## Traits

- `Persistent`
- `Algebra`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Set

- `Set` (typealias)
- `__Set` (struct)
- `__Set.Index` (typealias)
- `__Set.Protocol` (typealias)

### Set_Algebra_Test_Support

- `Fixture` (struct)
- `Fixture.IterableIterator` (typealias)

### Set_Ordered

- `__Set.Ordered` (typealias)
- `__SetOrdered` (struct)

### Set_Persistent

- `__Set.Persistent` (typealias)
- `__SetPersistent` (struct)
- `__SetPersistent.IterableIterator` (typealias)
- `__SetPersistent.Iterator` (struct)
