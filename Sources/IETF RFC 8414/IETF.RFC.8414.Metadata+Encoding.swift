extension IETF.RFC.`8414`.Metadata {
    public func encoded() -> [UInt8] {
        var count = Storage.Count()
        encode(&count)
        var bytes: [UInt8] = []
        bytes.reserveCapacity(count.value)
        encode(&bytes)
        return bytes
    }

    func encode<S: Sink>(_ sink: inout S) {
        sink.append(0x7B)
        var first = true
        var ordinal = 0
        while let parameter = Parameter(rawValue: ordinal) {
            ordinal += 1
            guard let range = range(parameter) else { continue }
            if !first { sink.append(0x2C) }
            first = false
            sink.append(0x22)
            sink.append(contentsOf: parameter.name)
            sink.append(0x22)
            sink.append(0x3A)
            guard parameter.isList else {
                string(storage[range], &sink)
                continue
            }
            sink.append(0x5B)
            var index = range.lowerBound
            while index < range.upperBound {
                if index > range.lowerBound { sink.append(0x2C) }
                let start = index + 4
                index = start + Storage.length(at: index, in: storage)
                string(storage[start..<index], &sink)
            }
            sink.append(0x5D)
        }
        sink.append(0x7D)
    }

    func string<S: Sink>(_ bytes: ArraySlice<UInt8>, _ sink: inout S) {
        sink.append(0x22)
        Escape.escape(bytes, into: &sink)
        sink.append(0x22)
    }
}
