extension IETF.RFC.`8414`.Metadata {
    struct Extent {
        let start: Int
        let end: Int
    }
}

extension IETF.RFC.`8414`.Metadata.Extent {
    @inline(always)
    func slice(of storage: [UInt8]) -> ArraySlice<UInt8> {
        guard start >= 0, start < end, end <= storage.count else { return [] }
        return storage[start..<end]
    }
}

extension IETF.RFC.`8414`.Metadata.Extent: Swift.Sendable {}
