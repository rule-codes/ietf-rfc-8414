import IETF_RFC_8414
import Testing

@Suite
struct `IETF.RFC.8414 Tests` {
    static let example = #"""
        {"issuer":"https://server.example.com","authorization_endpoint":"https://server.example.com/authorize","token_endpoint":"https://server.example.com/token","token_endpoint_auth_methods_supported":["client_secret_basic","private_key_jwt"],"jwks_uri":"https://server.example.com/jwks.json","registration_endpoint":"https://server.example.com/register","scopes_supported":["openid","profile","email","address","phone","offline_access"],"response_types_supported":["code","code token"],"service_documentation":"http://server.example.com/service_documentation.html","ui_locales_supported":["en-US","en-GB","en-CA","fr-FR","fr-CA"]}
        """#
}

extension `IETF.RFC.8414 Tests` {
    @Test
    func `3.2 the example response reads`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8))
        #expect(metadata.issuer == "https://server.example.com")
        #expect(metadata.endpoint.token == "https://server.example.com/token")
        #expect(Array(metadata.response.types) == ["code", "code token"])
        #expect(metadata.scopes.count == 6)
        #expect(metadata.scopes.first { _ in true } == "openid")
        #expect(Array(metadata.supported.methods) == ["client_secret_basic", "private_key_jwt"])
    }

    @Test
    func `2 metadata reads back to an equal value`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(
            issuer: "https://server.example.com",
            endpoint: .init(
                authorization: "https://server.example.com/authorize",
                token: "https://server.example.com/token",
                registration: "https://server.example.com/register"
            ),
            scopes: ["openid", "offline_access"],
            response: .init(types: ["code"]),
            grants: ["authorization_code"],
            authentication: ["none"],
            challenge: ["S256"]
        )
        #expect(try IETF.RFC.`8414`.Metadata(decoding: metadata.encoded()) == metadata)
    }

    @Test
    func `2 omitted lists take the RFC's defaults`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(issuer: "https://server.example.com", response: .init(types: ["code"]))
        #expect(Array(metadata.supported.modes) == ["query", "fragment"])
        #expect(Array(metadata.supported.grants) == ["authorization_code", "implicit"])
        #expect(Array(metadata.supported.methods) == ["client_secret_basic"])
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
            try IETF.RFC.`8414`.Metadata(issuer: "http://server.example.com", response: .init(types: ["code"]))
        }
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(issuer: "https://server.example.com?x=1", response: .init(types: ["code"]))
        }
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(issuer: "https://server.example.com#x", response: .init(types: ["code"]))
        }
    }

    @Test
    func `3.1 the well-known string goes between the host and the path`() throws {
        #expect(try IETF.RFC.`8414`.Metadata.location(of: "https://example.com") == "https://example.com/.well-known/oauth-authorization-server")
        #expect(
            try IETF.RFC.`8414`.Metadata.location(of: "https://example.com/issuer1") == "https://example.com/.well-known/oauth-authorization-server/issuer1"
        )
        #expect(
            try IETF.RFC.`8414`.Metadata.location(of: "https://example.com/issuer1/") == "https://example.com/.well-known/oauth-authorization-server/issuer1"
        )
    }

    @Test
    func `3.3 metadata from another issuer is refused`() throws {
        #expect(throws: IETF.RFC.`8414`.Error.issuerMismatch) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8), from: "https://other.example.com")
        }
        #expect(try IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8), from: "https://server.example.com").issuer == "https://server.example.com")
    }

    @Test
    func `2 a scope that is not a scope token is refused`() {
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("scopes_supported", reason: "must hold scope tokens of RFC 6749 section 3.3")) {
            try IETF.RFC.`8414`.Metadata(
                decoding: Array(#"{"issuer":"https://server.example.com","response_types_supported":["code"],"scopes_supported":["read write"]}"#.utf8)
            )
        }
    }

    @Test
    func `3.2 escapes are read and the text round-trips`() throws {
        let text = #"{"issuer":"https:\/\/server.example.com","response_types_supported":["co\u0064e","\ud83d\ude00"],"jwks_uri":null}"#
        let metadata = try IETF.RFC.`8414`.Metadata(decoding: Array(text.utf8))
        #expect(metadata.issuer == "https://server.example.com")
        #expect(Array(metadata.response.types) == ["code", "\u{1F600}"])
        #expect(metadata.jwks == nil)
        #expect(try IETF.RFC.`8414`.Metadata(decoding: metadata.encoded()) == metadata)
        #expect(metadata.location == "https://server.example.com/.well-known/oauth-authorization-server")
    }

    @Test
    func `3.2 text that is not a JSON object is refused`() {
        #expect(throws: IETF.RFC.`8414`.Error.notAnObject) {
            try IETF.RFC.`8414`.Metadata(decoding: Array("[1]".utf8))
        }
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(#"{"issuer":"https://a.example"#.utf8))
        }
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("response_types_supported", reason: "must be a JSON array of strings")) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(#"{"issuer":"https://a.example","response_types_supported":["code",1]}"#.utf8))
        }
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("token_endpoint", reason: "must be a URI")) {
            try IETF.RFC.`8414`.Metadata(decoding: Array(#"{"issuer":"https://a.example","response_types_supported":["code"],"token_endpoint":"no uri"}"#.utf8))
        }
    }

    @Test
    func `2 a JSON object reads to the same metadata as its text`() throws {
        let value = try IETF.RFC.`8259`.Decode.parse(Array(Self.example.utf8).map { Byte(bitPattern: $0) })
        let object = try #require(value.object)
        #expect(try IETF.RFC.`8414`.Metadata(json: object) == IETF.RFC.`8414`.Metadata(decoding: Array(Self.example.utf8)))
    }
}

extension `IETF.RFC.8414 Tests` {
    @Test
    func `2 every parameter that was stated reads back`() throws {
        let stated = try IETF.RFC.`8414`.Metadata(
            issuer: "https://server.example.com",
            endpoint: .init(
                authorization: "https://server.example.com/authorize",
                token: "https://server.example.com/token",
                registration: "https://server.example.com/register",
                revocation: "https://server.example.com/revoke",
                introspection: "https://server.example.com/introspect"
            ),
            response: .init(types: ["code"], modes: ["form_post"]),
            grants: ["client_credentials"],
            authentication: ["private_key_jwt"],
            challenge: ["S256"]
        )
        let metadata = try IETF.RFC.`8414`.Metadata(decoding: stated.encoded())
        #expect(metadata.endpoint.authorization == "https://server.example.com/authorize")
        #expect(metadata.endpoint.token == "https://server.example.com/token")
        #expect(metadata.endpoint.registration == "https://server.example.com/register")
        #expect(metadata.endpoint.revocation == "https://server.example.com/revoke")
        #expect(metadata.endpoint.introspection == "https://server.example.com/introspect")
        #expect(metadata.response.modes.map(Array.init) == ["form_post"])
        #expect(metadata.grants.map(Array.init) == ["client_credentials"])
        #expect(metadata.authentication.map(Array.init) == ["private_key_jwt"])
        #expect(Array(metadata.challenge) == ["S256"])
        #expect(metadata.scopes.isEmpty)
    }

    @Test
    func `2 a list that states the default equals the default`() throws {
        let omitted = try IETF.RFC.`8414`.Metadata(issuer: "https://server.example.com", response: .init(types: ["code"]))
        let stated = try IETF.RFC.`8414`.Metadata(
            issuer: "https://server.example.com",
            response: .init(types: ["code"]),
            grants: ["authorization_code", "implicit"]
        )
        #expect(stated.supported.grants == omitted.supported.grants)
        #expect(omitted.supported.grants == omitted.supported.grants)
        #expect(omitted.supported.grants != omitted.supported.modes)
        #expect(omitted.supported.methods.contains("client_secret_basic"))
        #expect(!omitted.supported.methods.contains("none"))
        #expect(Array(omitted.challenge) == [])
    }

    @Test
    func `2 an empty optional list is absent for scopes and present for grants`() throws {
        let text = #"{"issuer":"https://a.example","response_types_supported":["code"],"scopes_supported":[],"grant_types_supported":[]}"#
        let metadata = try IETF.RFC.`8414`.Metadata(decoding: Array(text.utf8))
        #expect(metadata.scopes.isEmpty)
        #expect(metadata.supported.grants.isEmpty)
        let encoded = String(decoding: metadata.encoded(), as: UTF8.self)
        #expect(!encoded.contains("scopes_supported"))
        #expect(encoded.contains("grant_types_supported"))
    }

    @Test
    func `3.2 a control character is written as an escape`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(issuer: "https://server.example.com", response: .init(types: ["a\u{1F}b"]))
        let encoded = metadata.encoded()
        #expect(String(decoding: encoded, as: UTF8.self).contains(#"a\u001fb"#))
        #expect(try IETF.RFC.`8414`.Metadata(decoding: encoded) == metadata)
    }

    @Test(arguments: ["https://user@[2001:db8::1]:8443", "https://[2001:db8::1]"])
    func `2 an issuer may name an address literal and a port`(issuer: String) throws {
        let metadata = try IETF.RFC.`8414`.Metadata(issuer: issuer, response: .init(types: ["code"]))
        #expect(metadata.location == issuer + "/.well-known/oauth-authorization-server")
    }

    @Test(arguments: ["https:server.example.com", "https://", "https://[2001:db8::1"])
    func `2 an issuer without a well-formed host is refused`(issuer: String) {
        #expect(throws: IETF.RFC.`8414`.Error.self) {
            try IETF.RFC.`8414`.Metadata(issuer: issuer, response: .init(types: ["code"]))
        }
    }
}
