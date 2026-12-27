extension IETF.RFC.`8414`.Metadata.List {
    enum Source: Sendable {
        case storage([UInt8], IETF.RFC.`8414`.Metadata.Extent)
        case `default`(Default)
    }
}
