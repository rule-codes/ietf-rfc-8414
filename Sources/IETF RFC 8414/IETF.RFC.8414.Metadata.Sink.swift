extension IETF.RFC.`8414`.Metadata {

    protocol Sink: Output {
        var position: Int { get }
        mutating func patch(at position: Int, length: Int)
        mutating func truncate(to position: Int)
    }
}

extension Swift::Array: IETF.RFC.`8414`.Metadata.Output where Element == UInt8 {}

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
