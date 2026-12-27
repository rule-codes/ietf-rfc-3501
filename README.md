# ietf-rfc-3501

Use this package when you need to write IMAP4rev1 command lines or read server responses yourself, for a client that reads mail without changing it.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-3501", branch: "main")`
- `.product(name: "IETF RFC 3501", package: "ietf-rfc-3501")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 3501` (library)

## Traits

- `Coder`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_3501

- `IETF.RFC.3501` (enum)
- `IETF.RFC.3501.Body` (struct)
- `IETF.RFC.3501.Command` (enum)
- `IETF.RFC.3501.Command.Error` (enum)
- `IETF.RFC.3501.Command.Kind` (enum)
- `IETF.RFC.3501.Date` (struct)
- `IETF.RFC.3501.Date.Month` (enum)
- `IETF.RFC.3501.Date.Time` (struct)
- `IETF.RFC.3501.Fetch` (enum)
- `IETF.RFC.3501.Fetch.Attribute` (enum)
- `IETF.RFC.3501.Fetch.Item` (enum)
- `IETF.RFC.3501.Fetch.Section` (enum)
- `IETF.RFC.3501.Mailbox` (struct)
- `IETF.RFC.3501.Response` (enum)
- `IETF.RFC.3501.Response.Code` (enum)
- `IETF.RFC.3501.Response.Condition` (struct)
- `IETF.RFC.3501.Response.Data` (enum)
- `IETF.RFC.3501.Response.Error` (enum)
- `IETF.RFC.3501.Response.List` (struct)
- `IETF.RFC.3501.Response.Status` (enum)
- `IETF.RFC.3501.Response.Stream` (struct)
- `IETF.RFC.3501.Search` (enum)
- `IETF.RFC.3501.Search.Key` (enum)
- `IETF.RFC.3501.SequenceSet` (struct)
- `IETF.RFC.3501.SequenceSet.Range` (struct)
- `IETF.RFC.3501.Tag` (struct)
