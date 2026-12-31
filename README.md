# ietf-rfc-8414

An independent implementation of IETF RFC 8414. Not affiliated with, endorsed by or certified by the IETF.

RFC 8414, OAuth 2.0 Authorization Server Metadata.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

Only this package's own tests cover it: no public test program and no public test data does.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8414", branch: "main")`
- `.product(name: "IETF RFC 8414", package: "ietf-rfc-8414")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 8414` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_8414

- `IETF.RFC.8414` (enum)
- `IETF.RFC.8414.Error` (enum)
- `IETF.RFC.8414.Metadata` (struct)
- `IETF.RFC.8414.Metadata.Endpoint` (struct)
- `IETF.RFC.8414.Metadata.Endpoint.Values` (struct)
- `IETF.RFC.8414.Metadata.List` (struct)
- `IETF.RFC.8414.Metadata.List.Iterator` (struct)
- `IETF.RFC.8414.Metadata.Response` (struct)
- `IETF.RFC.8414.Metadata.Response.Values` (struct)
- `IETF.RFC.8414.Metadata.Supported` (struct)
