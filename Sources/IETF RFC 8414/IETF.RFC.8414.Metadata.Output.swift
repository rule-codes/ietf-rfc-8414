extension IETF.RFC.`8414`.Metadata {
    protocol Output {
        mutating func append(_ byte: UInt8)
    }
}

extension IETF.RFC.`8414`.Metadata.Output {
    mutating func append(contentsOf string: String) {
        for byte in string.utf8 { append(byte) }
    }
}
