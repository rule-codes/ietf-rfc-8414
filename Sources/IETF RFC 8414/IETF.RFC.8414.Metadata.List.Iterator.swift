extension IETF.RFC.`8414`.Metadata.List {
    public struct Iterator {
        let source: Source
        var index: Int
    }
}

extension IETF.RFC.`8414`.Metadata.List.Iterator: Swift::IteratorProtocol {
    public mutating func next() -> String? {
        switch element() {
        case .bytes(let bytes): String(decoding: bytes, as: UTF8.self)
        case .literal(let string): string
        case nil: nil
        }
    }

    mutating func element() -> IETF.RFC.`8414`.Metadata.List.Entry? {
        switch source {
        case .storage(let storage, let list):
            let bytes = storage.span
            guard let extent = IETF.RFC.`8414`.Metadata.Storage.next(bytes.part(0, list.end), &index) else { return nil }
            return .bytes(extent.slice(of: storage))

        case .default(let list):
            guard index < list.count else { return nil }
            defer { index &+= 1 }
            return .literal(list.element(index))
        }
    }
}

extension IETF.RFC.`8414`.Metadata.List.Iterator: Swift.Sendable {}
