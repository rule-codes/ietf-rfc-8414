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
        storage.reserveCapacity(count.position)
        values.fill(&storage)
        try self.init(checking: storage)
    }
}

extension IETF.RFC.`8414`.Metadata {
    public var issuer: String { String(decoding: text(.issuer).slice(of: storage), as: UTF8.self) }

    public var jwks: String? { string(.jwks) }

    public var scopes: List { List(storage: storage, extent: text(.scopes)) }

    public var grants: List? { list(.grants) }

    public var authentication: List? { list(.authentication) }

    public var challenge: List { List(storage: storage, extent: text(.challenge)) }

    public var endpoint: Endpoint { Endpoint(metadata: self) }

    public var response: Response { Response(metadata: self) }

    public var supported: Supported { Supported(metadata: self) }
}

extension IETF.RFC.`8414`.Metadata {
    func extent(_ parameter: Parameter) -> Extent? {
        let bytes = storage.span
        var index = 0
        var before = parameter.rawValue
        while before > 0 {
            _ = Storage.next(bytes, &index)
            before -= 1
        }
        return Storage.next(bytes, &index)
    }

    func text(_ parameter: Parameter) -> Extent { extent(parameter) ?? Extent(start: 0, end: 0) }

    func string(_ parameter: Parameter) -> String? {
        extent(parameter).map { String(decoding: $0.slice(of: storage), as: UTF8.self) }
    }

    func list(_ parameter: Parameter) -> List? {
        extent(parameter).map { List(storage: storage, extent: $0) }
    }
}
