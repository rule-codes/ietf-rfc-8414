extension IETF.RFC.`8414`.Metadata {

    protocol Sink: Output {
        var position: Int { get }
        mutating func patch(at header: Int)
    }
}

extension Swift::Array: IETF.RFC.`8414`.Metadata.Output where Element == UInt8 {}

extension Swift::Array: IETF.RFC.`8414`.Metadata.Sink where Element == UInt8 {
    var position: Int { count }

    mutating func patch(at header: Int) {
        let length = count &- header &- 8
        for offset in 0..<8 {
            self[header &+ offset] = UInt8(truncatingIfNeeded: length >> (offset &* 8))
        }
    }
}
