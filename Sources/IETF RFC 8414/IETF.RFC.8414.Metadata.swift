internal import Byte

extension IETF.RFC.`8414` {
    // UNFROZEN: holds a subset of the RFC 8414 metadata parameters; more will be added
    public struct Metadata: Hashable, Sendable {
        public let issuer: IETF.RFC.`3986`.URI
        public let endpoint: Endpoint
        public let jwks: IETF.RFC.`3986`.URI?
        public let scopes: [IETF.RFC.`6749`.Scope.Token]
        public let response: Response
        public let grants: [String]?
        public let authentication: [String]?
        public let challenge: [String]

        public init(
            issuer: IETF.RFC.`3986`.URI,
            endpoint: Endpoint = Endpoint(),
            jwks: IETF.RFC.`3986`.URI? = nil,
            scopes: [IETF.RFC.`6749`.Scope.Token] = [],
            response: Response,
            grants: [String]? = nil,
            authentication: [String]? = nil,
            challenge: [String] = []
        ) throws(IETF.RFC.`8414`.Error) {
            guard issuer.scheme?.value.lowercased() == "https" else {
                throw .invalidParameter("issuer", reason: "must use the https scheme")
            }
            guard issuer.query == nil, issuer.fragment == nil else {
                throw .invalidParameter("issuer", reason: "must have no query or fragment")
            }
            if let jwks, jwks.scheme?.value.lowercased() != "https" {
                throw .invalidParameter("jwks_uri", reason: "must use the https scheme")
            }
            self.issuer = issuer
            self.endpoint = endpoint
            self.jwks = jwks
            self.scopes = scopes
            self.response = response
            self.grants = grants
            self.authentication = authentication
            self.challenge = challenge
        }
    }
}

extension IETF.RFC.`8414`.Metadata {
    public var supported: Supported {
        Supported(
            modes: response.modes ?? Supported.default.modes,
            grants: grants ?? Supported.default.grants,
            methods: authentication ?? Supported.default.methods
        )
    }
}

extension IETF.RFC.`8414`.Metadata {
    public var json: IETF.RFC.`8259`.Object {
        var object: IETF.RFC.`8259`.Object = ["issuer": .string(issuer.value)]
        Self.put(&object, "authorization_endpoint", endpoint.authorization)
        Self.put(&object, "token_endpoint", endpoint.token)
        Self.put(&object, "jwks_uri", jwks)
        Self.put(&object, "registration_endpoint", endpoint.registration)
        if !scopes.isEmpty { object["scopes_supported"] = Self.array(scopes.map(\.description)) }
        object["response_types_supported"] = Self.array(response.types)
        if let modes = response.modes { object["response_modes_supported"] = Self.array(modes) }
        if let grants { object["grant_types_supported"] = Self.array(grants) }
        if let authentication { object["token_endpoint_auth_methods_supported"] = Self.array(authentication) }
        Self.put(&object, "revocation_endpoint", endpoint.revocation)
        Self.put(&object, "introspection_endpoint", endpoint.introspection)
        if !challenge.isEmpty { object["code_challenge_methods_supported"] = Self.array(challenge) }
        return object
    }

    public func encoded() -> [UInt8] {
        IETF.RFC.`8259`.Encode.encode(.object(json))
    }

    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`8414`.Error) {
        guard let issuer = try Self.string(object, "issuer") else { throw .missingParameter("issuer") }
        guard let types = try Self.strings(object, "response_types_supported") else {
            throw .missingParameter("response_types_supported")
        }
        try self.init(
            issuer: Self.uri(issuer, "issuer"),
            endpoint: Endpoint(
                authorization: Self.uri(object, "authorization_endpoint"),
                token: Self.uri(object, "token_endpoint"),
                registration: Self.uri(object, "registration_endpoint"),
                revocation: Self.uri(object, "revocation_endpoint"),
                introspection: Self.uri(object, "introspection_endpoint")
            ),
            jwks: Self.uri(object, "jwks_uri"),
            scopes: Self.scopes(object, "scopes_supported"),
            response: Response(types: types, modes: Self.strings(object, "response_modes_supported")),
            grants: Self.strings(object, "grant_types_supported"),
            authentication: Self.strings(object, "token_endpoint_auth_methods_supported"),
            challenge: Self.strings(object, "code_challenge_methods_supported") ?? []
        )
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>) throws(IETF.RFC.`8414`.Error) {
        let value: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            value = try IETF.RFC.`8259`.Decode.parse(bytes.map { Byte(bitPattern: $0) })
        } catch {
            throw .invalidJSON(error)
        }
        guard let object = value.object else { throw .notAnObject }
        try self.init(json: object)
    }

    public init(decoding bytes: some Swift::Sequence<UInt8>, from requested: IETF.RFC.`3986`.URI) throws(IETF.RFC.`8414`.Error) {
        try self.init(decoding: bytes)
        guard issuer.value == requested.value else { throw .issuerMismatch }
    }

    static func put(_ object: inout IETF.RFC.`8259`.Object, _ name: String, _ uri: IETF.RFC.`3986`.URI?) {
        if let uri { object[name] = .string(uri.value) }
    }

    static func array(_ strings: [String]) -> IETF.RFC.`8259`.Value {
        .array(.init(strings.map { .string($0) }))
    }

    static func uri(_ text: String, _ name: String) throws(IETF.RFC.`8414`.Error) -> IETF.RFC.`3986`.URI {
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            throw .invalidParameter(name, reason: "must be a URI")
        }
    }

    static func uri(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`8414`.Error) -> IETF.RFC.`3986`.URI? {
        guard let text = try string(object, name) else { return nil }
        return try uri(text, name)
    }

    static func string(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`8414`.Error) -> String? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let string = value.string else { throw .invalidParameter(name, reason: "must be a JSON string") }
        return string
    }

    static func scopes(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`8414`.Error) -> [IETF.RFC.`6749`.Scope.Token] {
        try (strings(object, name) ?? []).map { text throws(IETF.RFC.`8414`.Error) in
            do throws(IETF.RFC.`6749`.Error) {
                return try IETF.RFC.`6749`.Scope.Token(text)
            } catch {
                throw .invalidParameter(name, reason: "must hold scope tokens of RFC 6749 section 3.3")
            }
        }
    }

    static func strings(_ object: IETF.RFC.`8259`.Object, _ name: String) throws(IETF.RFC.`8414`.Error) -> [String]? {
        guard let value = object[name], !value.isNull else { return nil }
        guard let array = value.array else { throw .invalidParameter(name, reason: "must be a JSON array of strings") }
        return try array.map { element throws(IETF.RFC.`8414`.Error) in
            guard let string = element.string else { throw .invalidParameter(name, reason: "must be a JSON array of strings") }
            return string
        }
    }
}

extension IETF.RFC.`8414`.Metadata {
    public static let suffix = "oauth-authorization-server"

    public var location: IETF.RFC.`3986`.URI {
        get throws(IETF.RFC.`8414`.Error) { try Self.location(of: issuer) }
    }

    public static func location(of issuer: IETF.RFC.`3986`.URI, suffix: String = suffix) throws(IETF.RFC.`8414`.Error) -> IETF.RFC.`3986`.URI {
        let text = issuer.value
        guard let separator = text.firstRange(of: "://") else {
            throw .invalidParameter("issuer", reason: "must be an absolute https URI")
        }
        let afterScheme = text[separator.upperBound...]
        let end = afterScheme.firstIndex(of: "/") ?? text.endIndex
        var path = String(text[end...])
        while path.hasSuffix("/") { path.removeLast() }
        return try uri(String(text[..<end]) + "/.well-known/" + suffix + path, "issuer")
    }
}
