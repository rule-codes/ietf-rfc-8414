extension IETF.RFC.`8414`.Metadata {
    public func encoded() -> [UInt8] {
        var count = Storage.Count()
        encode(&count)
        var bytes: [UInt8] = []
        bytes.reserveCapacity(count.position)
        encode(&bytes)
        return bytes
    }

    func encode<S: Sink>(_ sink: inout S) {
        sink.append(0x7B)
        let bytes = storage.span
        var index = 0
        var first = true
        var ordinal = 0
        while let parameter = Parameter(rawValue: ordinal) {
            ordinal += 1
            guard let extent = Storage.next(bytes, &index) else { continue }
            if !first { sink.append(0x2C) }
            first = false
            sink.append(0x22)
            sink.append(contentsOf: parameter.name)
            sink.append(0x22)
            sink.append(0x3A)
            guard parameter.isList else {
                Escape.string(bytes.part(extent.start, extent.end), into: &sink)
                continue
            }
            sink.append(0x5B)
            let list = bytes.part(0, extent.end)
            var position = extent.start
            if let element = Storage.next(list, &position) { Escape.string(list.part(element.start, element.end), into: &sink) }
            while let element = Storage.next(list, &position) {
                sink.append(0x2C)
                Escape.string(list.part(element.start, element.end), into: &sink)
            }
            sink.append(0x5D)
        }
        sink.append(0x7D)
    }
}
