import IETF_RFC_8414
import Testing

@Suite
struct `IETF.RFC.8414 Tests` {
    static func uri(_ string: String) throws(IETF.RFC.`3986`.Error) -> IETF.RFC.`3986`.URI {
        try IETF.RFC.`3986`.URI(string)
    }

    static let example = #"""
        {"issuer":"https://server.example.com","authorization_endpoint":"https://server.example.com/authorize","token_endpoint":"https://server.example.com/token","token_endpoint_auth_methods_supported":["client_secret_basic","private_key_jwt"],"jwks_uri":"https://server.example.com/jwks.json","registration_endpoint":"https://server.example.com/register","scopes_supported":["openid","profile","email","address","phone","offline_access"],"response_types_supported":["code","code token"],"service_documentation":"http://server.example.com/service_documentation.html","ui_locales_supported":["en-US","en-GB","en-CA","fr-FR","fr-CA"]}
        """#
}

extension `IETF.RFC.8414 Tests` {
    @Test
    func `3.2 the example response reads`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8))
        #expect(metadata.issuer.value == "https://server.example.com")
        #expect(metadata.endpoint.token?.value == "https://server.example.com/token")
        #expect(metadata.response.types == ["code", "code token"])
        #expect(metadata.scopes.count == 6)
        #expect(metadata.scopes.first?.description == "openid")
        #expect(metadata.supported.methods == ["client_secret_basic", "private_key_jwt"])
    }

    @Test
    func `2 metadata reads back to an equal value`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(
            issuer: Self.uri("https://server.example.com"),
            endpoint: .init(
                authorization: Self.uri("https://server.example.com/authorize"),
                token: Self.uri("https://server.example.com/token"),
                registration: Self.uri("https://server.example.com/register")
            ),
            scopes: [.init("openid"), .init("offline_access")],
            response: .init(types: ["code"]),
            grants: ["authorization_code"],
            authentication: ["none"],
            challenge: ["S256"]
        )
        #expect(try IETF.RFC.`8414`.Metadata(decoding: metadata.encoded()) == metadata)
    }

    @Test
    func `2 omitted lists take the RFC's defaults`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(issuer: Self.uri("https://server.example.com"), response: .init(types: ["code"]))
        #expect(metadata.supported.modes == ["query", "fragment"])
        #expect(metadata.supported.grants == ["authorization_code", "implicit"])
        #expect(metadata.supported.methods == ["client_secret_basic"])
    }

    @Test
    func `2 the issuer and the response types are required`() {
        #expect(throws: IETF.RFC.`8414`.Error.missingParameter("issuer")) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(#"{"response_types_supported":["code"]}"#.utf8))
        }
        #expect(throws: IETF.RFC.`8414`.Error.missingParameter("response_types_supported")) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(#"{"issuer":"https://server.example.com"}"#.utf8))
        }
    }

    @Test
    func `2 the issuer is https with no query or fragment`() {
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(issuer: Self.uri("http://server.example.com"), response: .init(types: ["code"]))
        }
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(issuer: Self.uri("https://server.example.com?x=1"), response: .init(types: ["code"]))
        }
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(issuer: Self.uri("https://server.example.com#x"), response: .init(types: ["code"]))
        }
    }

    @Test
    func `3.1 the well-known string goes between the host and the path`() throws {
        #expect(try IETF.RFC.`8414`.Metadata.location(of: Self.uri("https://example.com")).value == "https://example.com/.well-known/oauth-authorization-server")
        #expect(
            try IETF.RFC.`8414`.Metadata.location(of: Self.uri("https://example.com/issuer1")).value
                == "https://example.com/.well-known/oauth-authorization-server/issuer1"
        )
        #expect(
            try IETF.RFC.`8414`.Metadata.location(of: Self.uri("https://example.com/issuer1/")).value
                == "https://example.com/.well-known/oauth-authorization-server/issuer1"
        )
    }

    @Test
    func `3.3 metadata from another issuer is refused`() throws {
        #expect(throws: IETF.RFC.`8414`.Error.issuerMismatch) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8), from: Self.uri("https://other.example.com"))
        }
        #expect(try IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8), from: Self.uri("https://server.example.com")).issuer.value == "https://server.example.com")
    }

    @Test
    func `2 a scope that is not a scope token is refused`() {
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("scopes_supported", reason: "must hold scope tokens of RFC 6749 section 3.3")) {
            try IETF.RFC.`8414`.Metadata(
                decoding: Array(#"{"issuer":"https://server.example.com","response_types_supported":["code"],"scopes_supported":["read write"]}"#.utf8)
            )
        }
    }
}
