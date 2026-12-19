internal import Byte

extension IETF.RFC.`8414`.Metadata {
    public init(decoding bytes: borrowing Span<UInt8>) throws(IETF.RFC.`8414`.Error) {
        let storage = try bytes.bytes { (bytes: borrowing Span<Byte>) throws(IETF.RFC.`8414`.Error) -> [UInt8] in
            try Self.decode(bytes)
        }
        try self.init(checking: storage)
    }

    public init(decoding bytes: [UInt8]) throws(IETF.RFC.`8414`.Error) {
        try self.init(decoding: bytes.span)
    }

    public init(decoding bytes: [UInt8], from requested: String) throws(IETF.RFC.`8414`.Error) {
        try self.init(decoding: bytes.span)
        guard let issuer = range(.issuer), storage[issuer].elementsEqual(requested.utf8) else {
            throw .issuerMismatch
        }
    }
}

extension IETF.RFC.`8414`.Metadata {
    typealias Stream = Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>

    static func decode(_ bytes: borrowing Span<Byte>) throws(IETF.RFC.`8414`.Error) -> [UInt8] {
        var scanned: Found?
        do throws(IETF.RFC.`8259`.Error) {
            scanned = try Found(bytes)
        } catch {
            scanned = nil
        }
        guard let found = scanned else { throw failure(bytes) }
        var count = Storage.Count()
        try found.fill(&count, bytes)
        var storage: [UInt8] = []
        storage.reserveCapacity(count.value)
        try found.fill(&storage, bytes)
        return storage
    }

    static func failure(_ bytes: borrowing Span<Byte>) -> IETF.RFC.`8414`.Error {
        do throws(IETF.RFC.`8259`.Error) {
            _ = try IETF.RFC.`8259`.Decode.parse(bytes)
            return .notAnObject
        } catch {
            return .invalidJSON(error)
        }
    }

    static func offset(_ position: Text.Position) -> Int {
        Int(exactly: position) ?? 0
    }
}

extension IETF.RFC.`8414`.Metadata {
    struct Found {
        var values: InlineArray<13, Range<Int>?>

        init?(_ bytes: borrowing Span<Byte>) throws(IETF.RFC.`8259`.Error) {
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
                    let keyEnd = offset(stream.position)
                    guard try stream.next() == .colon, stream.peek() != nil else { return nil }
                    let value = offset(stream.position)
                    try stream.skip()
                    if let parameter = Self.parameter(bytes, (key + 1)..<(keyEnd - 1)) {
                        values[parameter.rawValue] = value..<offset(stream.position)
                    }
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
    static func parameter(_ bytes: borrowing Span<Byte>, _ key: Range<Int>) -> IETF.RFC.`8414`.Metadata.Parameter? {
        var ordinal = 0
        while let parameter = IETF.RFC.`8414`.Metadata.Parameter(rawValue: ordinal) {
            var match = IETF.RFC.`8414`.Metadata.Match(name: parameter.name)
            IETF.RFC.`8414`.Metadata.Escape.unescape(bytes, key, into: &match)
            if match.isMatch { return parameter }
            ordinal += 1
        }
        return nil
    }

    func fill<S: IETF.RFC.`8414`.Metadata.Sink>(_ sink: inout S, _ bytes: borrowing Span<Byte>) throws(IETF.RFC.`8414`.Error) {
        var ordinal = 0
        while let parameter = IETF.RFC.`8414`.Metadata.Parameter(rawValue: ordinal) {
            ordinal += 1
            let range = values[parameter.rawValue]
            try IETF.RFC.`8414`.Metadata.Storage.entry(&sink) { (sink: inout S) throws(IETF.RFC.`8414`.Error) -> Bool in
                guard let range, bytes[range.lowerBound].underlying != 0x6E else { return false }
                if parameter.isList {
                    return try Self.list(parameter, bytes, range, &sink)
                }
                guard bytes[range.lowerBound].underlying == 0x22 else {
                    throw .invalidParameter(parameter.name, reason: "must be a JSON string")
                }
                IETF.RFC.`8414`.Metadata.Escape.unescape(bytes, (range.lowerBound + 1)..<(range.upperBound - 1), into: &sink)
                return true
            }
        }
    }

    static func list<S: IETF.RFC.`8414`.Metadata.Sink>(
        _ parameter: IETF.RFC.`8414`.Metadata.Parameter,
        _ bytes: borrowing Span<Byte>,
        _ range: Range<Int>,
        _ sink: inout S
    ) throws(IETF.RFC.`8414`.Error) -> Bool {
        let span = bytes.extracting(range)
        var stream = IETF.RFC.`8414`.Metadata.Stream(span)
        var written: Bool?
        do throws(IETF.RFC.`8259`.Error) {
            written = try strings(parameter, span, &stream, &sink)
        } catch {
            written = nil
        }
        guard let written else {
            throw .invalidParameter(parameter.name, reason: "must be a JSON array of strings")
        }
        return written
    }

    static func strings<S: IETF.RFC.`8414`.Metadata.Sink>(
        _ parameter: IETF.RFC.`8414`.Metadata.Parameter,
        _ span: borrowing Span<Byte>,
        _ stream: inout IETF.RFC.`8414`.Metadata.Stream,
        _ sink: inout S
    ) throws(IETF.RFC.`8259`.Error) -> Bool? {
        guard try stream.next() == .arrayStart else { return nil }
        if stream.peek()?.underlying == 0x5D { return !parameter.isEmptyAbsent }
        while true {
            guard stream.peek()?.underlying == 0x22 else { return nil }
            let start = IETF.RFC.`8414`.Metadata.offset(stream.position)
            try stream.skip()
            let end = IETF.RFC.`8414`.Metadata.offset(stream.position)
            IETF.RFC.`8414`.Metadata.Storage.element(&sink) { (sink: inout S) in
                IETF.RFC.`8414`.Metadata.Escape.unescape(span, (start + 1)..<(end - 1), into: &sink)
            }
            let separator = try stream.next()
            if separator == .arrayEnd { return true }
            guard separator == .comma else { return nil }
        }
    }
}
