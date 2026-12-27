internal import Byte

extension IETF.RFC.`8414`.Metadata {
    struct Found {
        var values: InlineArray<13, Value?>

        init?(_ bytes: Span<Byte>) throws(IETF.RFC.`8259`.Error) {
            values = .init(repeating: nil)
            var stream = Stream(bytes)
            guard try stream.next() == .objectStart else { return nil }
            if stream.peek()?.underlying == 0x7D {
                _ = try stream.next()
            } else {
                while true {
                    guard stream.peek()?.underlying == 0x22 else { return nil }
                    let key = offset(stream.position)
                    try stream.skip()
                    let name = bytes.part(key &+ 1, offset(stream.position) &- 1)
                    guard try stream.next() == .colon, let lead = stream.peek()?.underlying else { return nil }
                    let start = offset(stream.position)
                    try stream.skip()
                    set(name, Value(extent: Extent(start: start, end: offset(stream.position)), lead: lead))
                    let separator = try stream.next()
                    if separator == .objectEnd { break }
                    guard separator == .comma else { return nil }
                }
            }
            guard try stream.next() == nil else { return nil }
        }
    }
}

extension IETF.RFC.`8414`.Metadata.Found {
    mutating func set(_ name: Span<Byte>, _ value: Value) {
        var key = Key()
        IETF.RFC.`8414`.Metadata.Escape.unescape(name, into: &key)
        for ordinal in values.indices {
            if let parameter = IETF.RFC.`8414`.Metadata.Parameter(rawValue: ordinal), key.isEqual(to: parameter.name) {
                values[ordinal] = value.lead == 0x6E ? nil : value
                return
            }
        }
    }

    func fill<S: IETF.RFC.`8414`.Metadata.Sink>(_ sink: inout S, _ bytes: Span<Byte>) throws(IETF.RFC.`8414`.Error) {
        for ordinal in values.indices {
            if let parameter = IETF.RFC.`8414`.Metadata.Parameter(rawValue: ordinal) {
                guard let value = values[ordinal] else {
                    IETF.RFC.`8414`.Metadata.Storage.absent(&sink)
                    continue
                }
                if parameter.isList {
                    try Self.list(parameter, bytes.part(value.extent.start, value.extent.end), &sink)
                    continue
                }
                guard value.lead == 0x22 else {
                    throw .invalidParameter(parameter.name, reason: "must be a JSON string")
                }
                let header = IETF.RFC.`8414`.Metadata.Storage.header(&sink)
                IETF.RFC.`8414`.Metadata.Escape.unescape(bytes.part(value.extent.start &+ 1, value.extent.end &- 1), into: &sink)
                sink.patch(at: header)
            }
        }
    }

    static func list<S: IETF.RFC.`8414`.Metadata.Sink>(
        _ parameter: IETF.RFC.`8414`.Metadata.Parameter,
        _ span: Span<Byte>,
        _ sink: inout S
    ) throws(IETF.RFC.`8414`.Error) {
        var isRead = false
        do throws(IETF.RFC.`8259`.Error) {
            isRead = try strings(parameter, span, &sink)
        } catch {
            isRead = false
        }
        guard isRead else {
            throw .invalidParameter(parameter.name, reason: "must be a JSON array of strings")
        }
    }

    static func strings<S: IETF.RFC.`8414`.Metadata.Sink>(
        _ parameter: IETF.RFC.`8414`.Metadata.Parameter,
        _ span: Span<Byte>,
        _ sink: inout S
    ) throws(IETF.RFC.`8259`.Error) -> Bool {
        var stream = IETF.RFC.`8414`.Metadata.Stream(span)
        guard try stream.next() == .arrayStart else { return false }
        let isEmpty = stream.peek()?.underlying == 0x5D
        if isEmpty, parameter.isEmptyAbsent {
            IETF.RFC.`8414`.Metadata.Storage.absent(&sink)
            return true
        }
        let header = IETF.RFC.`8414`.Metadata.Storage.header(&sink)
        while !isEmpty {
            guard stream.peek()?.underlying == 0x22 else { return false }
            let start = IETF.RFC.`8414`.Metadata.offset(stream.position)
            try stream.skip()
            let text = span.part(start &+ 1, IETF.RFC.`8414`.Metadata.offset(stream.position) &- 1)
            let element = IETF.RFC.`8414`.Metadata.Storage.header(&sink)
            IETF.RFC.`8414`.Metadata.Escape.unescape(text, into: &sink)
            sink.patch(at: element)
            let separator = try stream.next()
            if separator == .arrayEnd { break }
            guard separator == .comma else { return false }
        }
        sink.patch(at: header)
        return true
    }
}
