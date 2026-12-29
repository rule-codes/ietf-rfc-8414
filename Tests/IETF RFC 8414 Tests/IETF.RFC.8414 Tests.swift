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

extension `IETF.RFC.8414 Tests` {
    static func metadata(_ members: String) throws(IETF.RFC.`8414`.Error) -> IETF.RFC.`8414`.Metadata {
        try .init(decoding: Array((#"{"issuer":"https://a.example","response_types_supported":["code"]"# + members + "}").utf8))
    }

    static func object(_ members: String) throws -> IETF.RFC.`8259`.Object {
        let text = #"{"issuer":"https://a.example","response_types_supported":["code"]"# + members + "}"
        return try #require(try IETF.RFC.`8259`.Decode.parse(Array(text.utf8).map { Byte(bitPattern: $0) }).object)
    }

    @Test
    func `3.2 the text holds every parameter in one order`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(
            issuer: "https://a.example",
            endpoint: .init(
                authorization: "https://a.example/a",
                token: "https://a.example/t",
                registration: "https://a.example/r",
                revocation: "https://a.example/v",
                introspection: "https://a.example/i"
            ),
            jwks: "https://a.example/j",
            scopes: ["openid", "email"],
            response: .init(types: ["code", "code token", "none"], modes: []),
            grants: ["implicit"],
            authentication: ["none"],
            challenge: ["S256", "plain"]
        )
        let text = #"""
            {"issuer":"https://a.example","authorization_endpoint":"https://a.example/a","token_endpoint":"https://a.example/t","jwks_uri":"https://a.example/j","registration_endpoint":"https://a.example/r","scopes_supported":["openid","email"],"response_types_supported":["code","code token","none"],"response_modes_supported":[],"grant_types_supported":["implicit"],"token_endpoint_auth_methods_supported":["none"],"revocation_endpoint":"https://a.example/v","introspection_endpoint":"https://a.example/i","code_challenge_methods_supported":["S256","plain"]}
            """#
        #expect(String(decoding: metadata.encoded(), as: UTF8.self) == text)
        #expect(metadata.jwks == "https://a.example/j")
        #expect(try IETF.RFC.`8414`.Metadata(decoding: Array(text.utf8)) == metadata)
    }

    @Test
    func `3.2 a quote, a backslash and a control character are escaped`() throws {
        let metadata = try IETF.RFC.`8414`.Metadata(issuer: "https://a.example", response: .init(types: ["\"\\\u{0}\u{9}\u{1A} é"]))
        #expect(
            String(decoding: metadata.encoded(), as: UTF8.self)
                == #"{"issuer":"https://a.example","response_types_supported":["\"\\\u0000\u0009\u001a é"]}"#
        )
    }

    @Test(arguments: [
        (#"\"\\\/\b\f\n\r\t"#, "\"\\/\u{8}\u{C}\n\r\t"),
        (#"\u0041\u007F\u0080\u07ff\u0800\uFFFF"#, "A\u{7F}\u{80}\u{7FF}\u{800}\u{FFFF}"),
        (#"\uD7FF\uE000\uabCD"#, "\u{D7FF}\u{E000}\u{ABCD}"),
        (#"\uD800\uDC00\uDBFF\uDFFF\ud83d\ude00"#, "\u{10000}\u{10FFFF}\u{1F600}"),
        ("", ""),
    ])
    func `3.2 an escape reads as the character it names`(text: String, expected: String) throws {
        let metadata = try Self.metadata(#","grant_types_supported":["\#(text)","end"]"#)
        #expect(metadata.grants.map(Array.init) == [expected, "end"])
    }

    @Test(arguments: [#"\uD800"#, #"\uD800x\uDBFF\n"#, #"\uD800\u0041"#, #"\uD800\uD83D\uDE00"#, #"\uDC00\uDFFFx"#, #"\uD800\uE000"#])
    func `3.2 an unpaired surrogate is refused`(text: String) {
        let error = #expect(throws: IETF.RFC.`8414`.Error.self) { try Self.metadata(#","grant_types_supported":["\#(text)","end"]"#) }
        let isSyntax = if case .invalidJSON = error { true } else { false }
        #expect(isSyntax)
    }

    @Test
    func `3.2 a name may hold escapes and the last value counts`() throws {
        let metadata = try Self.metadata(
            #" , "jwks\u005furi" : "https:\/\/a.example/1", "jwks_uri2":7, "jwks":{"a":[1]}, "jwks_uri":"https://a.example/2","token_endpoint":"a:b","token_endpoint":null"#
        )
        #expect(metadata.jwks == "https://a.example/2")
        #expect(metadata.endpoint.token == nil)
        #expect(try Self.metadata(#","jwks\u005furi":"https://a.example/1""#).jwks == "https://a.example/1")
    }

    @Test(arguments: ["jwks_urj", "jwks_ur", "jwks_uri\\u0000", "JWKS_URI", "", "token_endpoint_auth_methods_supported_by_the_server", "é"])
    func `2 a parameter with another name is ignored`(name: String) throws {
        #expect(try Self.metadata(#","\#(name)":"https://a.example/j""#) == Self.metadata(""))
    }

    @Test(arguments: [300, 70_000])
    func `3.2 a long text reads back whole`(count: Int) throws {
        let long = String(repeating: "a", count: count)
        let metadata = try IETF.RFC.`8414`.Metadata(
            issuer: "https://a.example/" + long,
            scopes: [long, "b"],
            response: .init(types: ["code"])
        )
        #expect(metadata.issuer == "https://a.example/" + long)
        #expect(Array(metadata.scopes) == [long, "b"])
        #expect(try IETF.RFC.`8414`.Metadata(decoding: metadata.encoded()) == metadata)
    }

    @Test
    func `3.2 an empty object states no issuer`() {
        #expect(throws: IETF.RFC.`8414`.Error.missingParameter("issuer")) {
            try IETF.RFC.`8414`.Metadata(decoding: Array("{}".utf8))
        }
    }

    @Test(arguments: [
        "", "{1:2}", #"{"a" 1}"#, #"{"a":"#, #"{"a":}"#, #"{"a":1 "b":2}"#, #"{"a":1]"#, "{} 1", #"{"a":"\x"}"#, #"{"a":1,}"#,
        #"{"grant_types_supported":["a" "b"]}"#, #"{"grant_types_supported":["a",]}"#, #"{"grant_types_supported":[,"a"]}"#,
        #"{"grant_types_supported":["a":"b"]}"#, #"{"grant_types_supported":[x]}"#, #"{"grant_types_supported":["a"x]}"#,
    ])
    func `3.2 text that is not JSON is refused as such`(text: String) throws {
        let error = #expect(throws: IETF.RFC.`8414`.Error.self) { try IETF.RFC.`8414`.Metadata(decoding: Array(text.utf8)) }
        let isSyntax = if case .invalidJSON = error { true } else { false }
        #expect(isSyntax)
    }

    @Test(arguments: ["1", "true", #"["https://a.example"]"#, "{}"])
    func `2 a URI parameter is a JSON string`(value: String) {
        let error = IETF.RFC.`8414`.Error.invalidParameter("token_endpoint", reason: "must be a JSON string")
        #expect(throws: error) { try Self.metadata(#","token_endpoint":"# + value) }
        #expect(throws: error) { try IETF.RFC.`8414`.Metadata(json: Self.object(#","token_endpoint":"# + value)) }
    }

    @Test(arguments: ["1", #""code""#, "[1]", #"["code",null]"#, "{}"])
    func `2 a list parameter is a JSON array of strings`(value: String) {
        let error = IETF.RFC.`8414`.Error.invalidParameter("grant_types_supported", reason: "must be a JSON array of strings")
        #expect(throws: error) { try Self.metadata(#","grant_types_supported":"# + value) }
        #expect(throws: error) { try IETF.RFC.`8414`.Metadata(json: Self.object(#","grant_types_supported":"# + value)) }
    }

    @Test
    func `2 a JSON object with empty and null members reads as its text`() throws {
        let members =
            #","scopes_supported":[],"code_challenge_methods_supported":[],"grant_types_supported":[],"response_modes_supported":["a","b"],"jwks_uri":null"#
        let metadata = try IETF.RFC.`8414`.Metadata(json: Self.object(members))
        #expect(try metadata == Self.metadata(members))
        #expect(metadata.grants.map(Array.init) == [])
        #expect(
            String(decoding: metadata.encoded(), as: UTF8.self)
                == #"{"issuer":"https://a.example","response_types_supported":["code"],"response_modes_supported":["a","b"],"grant_types_supported":[]}"#
        )
    }

    @Test(arguments: [
        ("https", "must be a URI"),
        ("", "must be a URI"),
        ("https://a.example/%4", "must be a URI"),
        ("http://a.example", "must use the https scheme"),
        ("httpt://a.example", "must use the https scheme"),
        ("https:/a.example", "must name a host"),
        ("https:a.example", "must name a host"),
        ("https://a.example?", "must have no query or fragment"),
        ("https://a.example#", "must have no query or fragment"),
        ("https://a.example?a#b", "must have no query or fragment"),
    ])
    func `2 an issuer that is refused says why`(issuer: String, reason: String) {
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("issuer", reason: reason)) {
            try IETF.RFC.`8414`.Metadata(issuer: issuer, response: .init(types: ["code"]))
        }
    }

    @Test
    func `2 only the key set must use the https scheme`() throws {
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("jwks_uri", reason: "must use the https scheme")) {
            try Self.metadata(#","jwks_uri":"http://a.example/j""#)
        }
        #expect(try Self.metadata(#","token_endpoint":"http://a.example/t""#).endpoint.token == "http://a.example/t")
        #expect(try Self.metadata(#","jwks_uri":"HTTPS://a.example/j""#).jwks == "HTTPS://a.example/j")
    }

    @Test(arguments: ["", "a\u{7F}", "é", "a\\b", "a\"", " "])
    func `2 a scope token holds visible ASCII only`(scope: String) {
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("scopes_supported", reason: "must hold scope tokens of RFC 6749 section 3.3")) {
            try IETF.RFC.`8414`.Metadata(issuer: "https://a.example", scopes: ["ok", scope], response: .init(types: ["code"]))
        }
    }

    @Test(arguments: [
        ("https://a.example//", "https://a.example/w/x"),
        ("https://a.example/b//", "https://a.example/w/x/b"),
        ("https://a.example/b/c?d/#e/", "https://a.example/w/x/b/c"),
        ("https://a.example#e", "https://a.example/w/x"),
        ("https://a.example?d", "https://a.example/w/x"),
        ("a+b-c.1://u:p%41@a.example:80/%fF:@", "a+b-c.1://u:p%41@a.example:80/w/x/%fF:@"),
        ("https://[::1]:09/", "https://[::1]:09/w/x"),
        ("https://a.example:", "https://a.example:/w/x"),
        ("https://1/?a?b/", "https://1/w/x"),
    ])
    func `3.1 the well-known string follows the host`(issuer: String, expected: String) throws {
        let location = try IETF.RFC.`8414`.Metadata.location(of: issuer, suffix: "x")
        #expect(location.replacing("/.well-known/", with: "/w/") == expected)
    }

    @Test(arguments: [
        "", "https", "https:/a.example", "://a.example", "1a://a.example", "a_b://a.example", "https://", "https://a.example/ ",
        "https://a.example/%4", "https://a.example/%", "https://a.example/%4g", "https://a.example/%g4", "https://a.example?%g4",
        "https://a.example? ", "https://a.example# ", "https://a.example#a#b", "https://:1", "https://u@", "https://u[@a.example",
        "https://a.example:1:2", "https://[::1", "https://[", "https://[::1]x", "https://[/]", "https://[a@b]", "https://a.example/é",
        "https://[::1]:a", "https://[%4]",
    ])
    func `3.1 text that names no host has no location`(issuer: String) {
        #expect(throws: IETF.RFC.`8414`.Error.invalidParameter("issuer", reason: "must be an absolute https URI")) {
            try IETF.RFC.`8414`.Metadata.location(of: issuer)
        }
    }

    @Test
    func `2 a list counts, holds and compares its elements`() throws {
        let metadata = try Self.metadata(#","grant_types_supported":["a","bc"],"response_modes_supported":["a","bc"],"scopes_supported":["a","bd"]"#)
        let grants = try #require(metadata.grants)
        #expect(grants.count == 2)
        #expect(grants == metadata.response.modes)
        #expect(grants != metadata.scopes)
        #expect(grants != metadata.response.types)
        #expect(grants.contains("bc"))
        #expect(!grants.contains("b"))
        #expect(metadata.supported.methods.count == 1)
        let omitted = try Self.metadata("")
        #expect(omitted.supported.modes.count == 2)
        #expect(!omitted.supported.modes.isEmpty)
        #expect(omitted.challenge.isEmpty)
    }
}
