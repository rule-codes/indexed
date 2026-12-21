# indexed

Use this package when you need a lazily generated, finite run of values addressed by typed positions, without storing them.

Class: atom.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/indexed", branch: "main")`
- `.product(name: "Indexed", package: "indexed")`
- `.product(name: "Indexed Test Support", package: "indexed")`

## Products

- `Indexed` (library)
- `Indexed Test Support` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Indexed

- `Indexed` (struct)
- `Indexed.Drain` (enum)
- `Indexed.Drop` (struct)
- `Indexed.Error` (enum)
- `Indexed.ForEach` (enum)
- `Indexed.Index` (typealias)
- `Indexed.Iterator` (struct)
- `Indexed.Prefix` (struct)
- `Indexed.Reversed` (struct)
- `Indexed.Reversed.Drop` (struct)
- `Indexed.Reversed.Iterator` (struct)
- `Indexed.Reversed.Prefix` (struct)

### Indexed_Test_Support

- `Indexed.Overflow` (enum)
