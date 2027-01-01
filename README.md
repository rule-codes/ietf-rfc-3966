# ietf-rfc-3966

An independent implementation of IETF RFC 3966. Not affiliated with, endorsed by or certified by the IETF.

Use this package to read and write tel URIs (RFC 3966), for example to turn a phone number into a dialling link.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3966", branch: "main")`
- `.product(name: "IETF RFC 3966", package: "ietf-rfc-3966")`

## Products

- `IETF RFC 3966` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_3966

- `IETF.RFC.3966` (enum)
- `IETF.RFC.3966.Error` (enum)
- `IETF.RFC.3966.Number` (enum)
- `IETF.RFC.3966.Number.Global` (struct)
- `IETF.RFC.3966.Number.Local` (struct)
- `IETF.RFC.3966.Number.Local.Context` (enum)
- `IETF.RFC.3966.Parameter` (struct)
- `IETF.RFC.3966.URI` (struct)

## Later documents

- Follows RFC 5341: Sections 3 and 4 create an IANA registry of tel URI parameters and values; they change no syntax or comparison rule that this package follows.
