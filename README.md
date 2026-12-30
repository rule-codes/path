# path

Use this package when you need to hold a file-system path as the platform's own code units and pass it to a system call, with no opinion about what the separators mean.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/path", branch: "main")`
- `.product(name: "Path", package: "path")`
- `.product(name: "Path Foundation Integration", package: "path")`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Path` (library)
- `Path Foundation Integration` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Path

- `Path` (struct)
- `Path.Borrowed` (typealias)
- `Path.Canonical` (enum)
- `Path.Canonical.Error` (enum)
- `Path.Char` (typealias)
- `Path.Codec` (typealias)
- `Path.Components` (struct)
- `Path.Components.Error` (enum)
- `Path.Containment` (enum)
- `Path.Containment.Error` (enum)
- `Path.Error` (enum)
- `Path.Extension` (struct)
- `Path.Extension.Error` (enum)
- `Path.Layout` (struct)
- `Path.Layout.Walk` (struct)
- `Path.Protocol` (typealias)
- `Path.Resolution` (enum)
- `Path.Resolution.Error` (enum)
- `Path.Root` (struct)
- `Path.Root.Kind` (enum)
- `Path.Scan` (enum)
- `Path.Small` (struct)
- `Path.Stem` (struct)
- `Path.Stem.Error` (enum)
- `Path.String` (enum)
- `Path.String.Conversion` (enum)
- `Path.String.Conversion.Error` (enum)
- `Path.String.Error` (enum)
- `Path.String.Scope` (struct)
- `Path.String.Scope.Array` (struct)
- `Path.Style` (struct)
- `Path.Unique` (struct)
- `Tagged.Canonical` (typealias)
- `Tagged.Error` (typealias)
- `Tagged.Resolution` (typealias)
- `Tagged.String` (typealias)
