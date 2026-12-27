internal import Byte

extension IETF.RFC.`8414`.Metadata {
    public init(decoding bytes: borrowing Span<UInt8>) throws(IETF.RFC.`8414`.Error) {
        let storage = try bytes.bytes { (bytes: borrowing Span<Byte>) throws(IETF.RFC.`8414`.Error) -> [UInt8] in
            try Self.decode(copy bytes)
        }
        try self.init(checking: storage)
    }

    public init(decoding bytes: [UInt8]) throws(IETF.RFC.`8414`.Error) {
        try self.init(decoding: bytes.span)
    }

    public init(decoding bytes: [UInt8], from requested: String) throws(IETF.RFC.`8414`.Error) {
        try self.init(decoding: bytes.span)
        guard text(.issuer).slice(of: storage).elementsEqual(requested.utf8) else { throw .issuerMismatch }
    }
}

extension IETF.RFC.`8414`.Metadata {
    typealias Stream = Lexer.Pull.Stream<IETF.RFC.`8259`.Pull.Tokens>

    static func decode(_ bytes: Span<Byte>) throws(IETF.RFC.`8414`.Error) -> [UInt8] {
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
        storage.reserveCapacity(count.position)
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
        Int(bitPattern: position)
    }
}
