extension IETF.RFC.`8414`.Metadata.Storage {
    struct Count {
        var position = 0
    }
}

extension IETF.RFC.`8414`.Metadata.Storage.Count: IETF.RFC.`8414`.Metadata.Sink {
    mutating func append(_ byte: UInt8) { position += 1 }

    mutating func patch(at header: Int) {}
}
