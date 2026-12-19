# ietf-rfc-8414

Use this package when an OAuth 2.0 client finds an authorization server from its issuer, or a server publishes its metadata: the metadata document of RFC 8414, its well-known location, and the check that the document is from the issuer asked.

Class: standard.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8414", branch: "main")`
- `.product(name: "IETF RFC 8414", package: "ietf-rfc-8414")`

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

## Laws

- The issuer is an https URL with no query and no fragment (section 2).
- `issuer` and `response_types_supported` are required. An omitted `response_modes_supported`, `grant_types_supported` or `token_endpoint_auth_methods_supported` means the RFC's default: `query` and `fragment`; `authorization_code` and `implicit`; `client_secret_basic`.
- The metadata lives at the issuer's host, then `/.well-known/oauth-authorization-server`, then the issuer's path without a terminating `/` (section 3).
- Each `scopes_supported` value is an RFC 6749 scope token: printable ASCII without space, `"` and `\`. Any other value is refused as `invalidParameter`.
- Metadata whose issuer is not the one it was fetched for is refused (section 3.3).
- Each endpoint URL and `jwks_uri` is an absolute RFC 3986 URI; `jwks_uri` uses https. Any other value is refused as `invalidParameter`.
- Metadata holds its parameters in one buffer: a decode, an init and an encode each make one allocation, and a parameter is read from the buffer as a string or a `List` of strings.
