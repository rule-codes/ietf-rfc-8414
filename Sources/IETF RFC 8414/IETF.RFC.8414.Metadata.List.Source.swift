extension IETF.RFC.`8414`.Metadata.List {
    enum Source: Sendable {
        case storage([UInt8], Range<Int>)
        case `default`(Default)
    }
}
