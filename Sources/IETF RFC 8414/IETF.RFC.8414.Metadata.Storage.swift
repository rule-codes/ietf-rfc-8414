extension IETF.RFC.`8414`.Metadata {
    enum Storage {}
}

extension IETF.RFC.`8414`.Metadata.Storage {

    static func length(at index: Int, in storage: [UInt8]) -> Int {
        Int(storage[index]) | Int(storage[index + 1]) << 8 | Int(storage[index + 2]) << 16 | Int(storage[index + 3]) << 24
    }

    static func range(of ordinal: Int, in storage: [UInt8]) -> Range<Int>? {
        var index = 0
        var current = 0
        while index < storage.count {
            let present = storage[index] == 1
            index += 1
            var end = index
            if present {
                end = index + 4 + length(at: index, in: storage)
            }
            if current == ordinal {
                return present ? (index + 4)..<end : nil
            }
            index = end
            current += 1
        }
        return nil
    }

    static func entry<S: IETF.RFC.`8414`.Metadata.Sink, Failure: Swift::Error>(
        _ sink: inout S,
        _ write: (inout S) throws(Failure) -> Bool
    ) throws(Failure) {
        let tag = sink.position
        sink.append(1)
        let header = sink.position
        sink.append(0)
        sink.append(0)
        sink.append(0)
        sink.append(0)
        if try write(&sink) {
            sink.patch(at: header, length: sink.position - header - 4)
        } else {
            sink.truncate(to: tag)
            sink.append(0)
        }
    }

    static func element<S: IETF.RFC.`8414`.Metadata.Sink, Failure: Swift::Error>(
        _ sink: inout S,
        _ write: (inout S) throws(Failure) -> Void
    ) throws(Failure) {
        let header = sink.position
        sink.append(0)
        sink.append(0)
        sink.append(0)
        sink.append(0)
        try write(&sink)
        sink.patch(at: header, length: sink.position - header - 4)
    }
}
