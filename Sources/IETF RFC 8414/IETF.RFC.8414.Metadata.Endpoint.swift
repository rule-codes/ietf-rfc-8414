extension IETF.RFC.`8414`.Metadata {
    public struct Endpoint: Sendable {
        let metadata: IETF.RFC.`8414`.Metadata
    }
}

extension IETF.RFC.`8414`.Metadata.Endpoint {
    public var authorization: String? { metadata.string(.authorization) }

    public var token: String? { metadata.string(.token) }

    public var registration: String? { metadata.string(.registration) }

    public var revocation: String? { metadata.string(.revocation) }

    public var introspection: String? { metadata.string(.introspection) }
}

extension IETF.RFC.`8414`.Metadata.Endpoint: Swift.Equatable {}
extension IETF.RFC.`8414`.Metadata.Endpoint: Swift.Hashable {}
