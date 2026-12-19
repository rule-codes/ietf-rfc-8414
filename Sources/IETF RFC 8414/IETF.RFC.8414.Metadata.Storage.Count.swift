extension IETF.RFC.`8414`.Metadata.Storage {
    struct Count {
        var position = 0
        var value = 0
    }
}

extension IETF.RFC.`8414`.Metadata.Storage.Count: IETF.RFC.`8414`.Metadata.Sink {
    mutating func append(_ byte: UInt8) {
        position += 1
        value = max(value, position)
    }

    mutating func patch(at position: Int, length: Int) {}

    mutating func truncate(to position: Int) { self.position = position }
}
