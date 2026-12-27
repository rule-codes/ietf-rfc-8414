extension IETF.RFC.`8414`.Metadata {
    enum Storage {}
}

extension IETF.RFC.`8414`.Metadata.Storage {
    static func length(_ bytes: Span<UInt8>) -> Int {
        guard bytes.count >= 8 else { return -1 }
        let low = UInt64(bytes[0]) | UInt64(bytes[1]) << 8 | UInt64(bytes[2]) << 16 | UInt64(bytes[3]) << 24
        let high = UInt64(bytes[4]) | UInt64(bytes[5]) << 8 | UInt64(bytes[6]) << 16 | UInt64(bytes[7]) << 24
        return Int(truncatingIfNeeded: high << 32 | low)
    }

    static func next(_ bytes: Span<UInt8>, _ index: inout Int) -> IETF.RFC.`8414`.Metadata.Extent? {
        let length = length(bytes.part(index, .max))
        let start = index &+ 8
        index = start
        guard length >= 0 else { return nil }
        index = start &+ length
        return .init(start: start, end: index)
    }

    static func absent<S: IETF.RFC.`8414`.Metadata.Sink>(_ sink: inout S) {
        for _ in 0..<8 { sink.append(0xFF) }
    }

    static func header<S: IETF.RFC.`8414`.Metadata.Sink>(_ sink: inout S) -> Int {
        let position = sink.position
        for _ in 0..<8 { sink.append(0) }
        return position
    }

    static func text<S: IETF.RFC.`8414`.Metadata.Sink>(_ string: String, _ sink: inout S) {
        let header = header(&sink)
        sink.append(contentsOf: string)
        sink.patch(at: header)
    }
}
