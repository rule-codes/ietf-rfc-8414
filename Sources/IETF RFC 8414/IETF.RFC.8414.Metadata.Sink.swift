extension IETF.RFC.`8414`.Metadata {
    protocol Sink {
        var position: Int { get }
        mutating func append(_ byte: UInt8)
        mutating func patch(at position: Int, length: Int)
        mutating func truncate(to position: Int)
    }
}

extension IETF.RFC.`8414`.Metadata.Sink {
    mutating func append(contentsOf string: String) {
        for byte in string.utf8 { append(byte) }
    }

    mutating func truncate(to position: Int) {}
}

extension Swift::Array: IETF.RFC.`8414`.Metadata.Sink where Element == UInt8 {
    var position: Int { count }

    mutating func patch(at position: Int, length: Int) {
        self[position] = UInt8(truncatingIfNeeded: length)
        self[position + 1] = UInt8(truncatingIfNeeded: length >> 8)
        self[position + 2] = UInt8(truncatingIfNeeded: length >> 16)
        self[position + 3] = UInt8(truncatingIfNeeded: length >> 24)
    }

    mutating func truncate(to position: Int) {
        removeLast(count - position)
    }
}
