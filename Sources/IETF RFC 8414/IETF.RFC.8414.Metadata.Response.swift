extension IETF.RFC.`8414`.Metadata {
    public struct Response: Sendable {
        let metadata: IETF.RFC.`8414`.Metadata
    }
}

extension IETF.RFC.`8414`.Metadata.Response {
    public var types: IETF.RFC.`8414`.Metadata.List {
        guard let types = metadata.list(.types) else { preconditionFailure("Checked metadata has response types") }
        return types
    }

    public var modes: IETF.RFC.`8414`.Metadata.List? { metadata.list(.modes) }
}

extension IETF.RFC.`8414`.Metadata.Response: Swift.Equatable {}
extension IETF.RFC.`8414`.Metadata.Response: Swift.Hashable {}
