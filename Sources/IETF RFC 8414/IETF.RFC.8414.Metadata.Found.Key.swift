extension IETF.RFC.`8414`.Metadata.Found {
    struct Key {
        var bytes: InlineArray<40, UInt8> = .init(repeating: 0)
        var count = 0
    }
}

extension IETF.RFC.`8414`.Metadata.Found.Key: IETF.RFC.`8414`.Metadata.Output {
    mutating func append(_ byte: UInt8) {
        if count >= 0, count < bytes.count { bytes[count] = byte }
        count += 1
    }

    func isEqual(to name: String) -> Bool {
        guard count == name.utf8.count else { return false }
        var letters = name.utf8.makeIterator()
        for index in bytes.indices where bytes[index] != letters.next() ?? 0 { return false }
        return true
    }
}
