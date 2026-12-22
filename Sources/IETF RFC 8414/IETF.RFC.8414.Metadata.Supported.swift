extension IETF.RFC.`8414`.Metadata {
    public struct Supported: Sendable {
        let metadata: IETF.RFC.`8414`.Metadata
    }
}

extension IETF.RFC.`8414`.Metadata.Supported {
    public var modes: IETF.RFC.`8414`.Metadata.List { metadata.list(.modes) ?? .init(default: .modes) }

    public var grants: IETF.RFC.`8414`.Metadata.List { metadata.list(.grants) ?? .init(default: .grants) }

    public var methods: IETF.RFC.`8414`.Metadata.List { metadata.list(.authentication) ?? .init(default: .methods) }
}

extension IETF.RFC.`8414`.Metadata.Supported: Swift.Equatable {}
extension IETF.RFC.`8414`.Metadata.Supported: Swift.Hashable {}
