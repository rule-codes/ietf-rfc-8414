extension IETF.RFC.`8414` {
    // UNFROZEN: holds a subset of the RFC 8414 metadata parameters; more will be added
    public struct Metadata: Hashable, Sendable {
        let storage: [UInt8]

        init(checking storage: [UInt8]) throws(IETF.RFC.`8414`.Error) {
            self.storage = storage
            try check()
        }
    }
}

extension IETF.RFC.`8414`.Metadata {
    public init(
        issuer: String,
        endpoint: Endpoint.Values = .init(),
        jwks: String? = nil,
        scopes: [String] = [],
        response: Response.Values,
        grants: [String]? = nil,
        authentication: [String]? = nil,
        challenge: [String] = []
    ) throws(IETF.RFC.`8414`.Error) {
        let values = Values(
            issuer: issuer,
            endpoint: endpoint,
            jwks: jwks,
            scopes: scopes,
            response: response,
            grants: grants,
            authentication: authentication,
            challenge: challenge
        )
        var count = Storage.Count()
        values.fill(&count)
        var storage: [UInt8] = []
        storage.reserveCapacity(count.value)
        values.fill(&storage)
        try self.init(checking: storage)
    }
}

extension IETF.RFC.`8414`.Metadata {
    public var issuer: String {
        guard let issuer = string(.issuer) else { preconditionFailure("Checked metadata has an issuer") }
        return issuer
    }

    public var jwks: String? { string(.jwks) }

    public var scopes: List { list(.scopes) ?? List() }

    public var grants: List? { list(.grants) }

    public var authentication: List? { list(.authentication) }

    public var challenge: List { list(.challenge) ?? List() }

    public var endpoint: Endpoint { Endpoint(metadata: self) }

    public var response: Response { Response(metadata: self) }

    public var supported: Supported { Supported(metadata: self) }
}

extension IETF.RFC.`8414`.Metadata {
    func range(_ parameter: Parameter) -> Range<Int>? {
        Storage.range(of: parameter.rawValue, in: storage)
    }

    func string(_ parameter: Parameter) -> String? {
        guard let range = range(parameter) else { return nil }
        return String(decoding: storage[range], as: UTF8.self)
    }

    func list(_ parameter: Parameter) -> List? {
        guard let range = range(parameter) else { return nil }
        return List(storage: storage, range: range)
    }
}
