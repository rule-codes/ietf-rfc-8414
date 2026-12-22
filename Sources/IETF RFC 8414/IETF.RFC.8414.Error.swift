extension IETF.RFC.`8414` {
    // UNFROZEN: new parse and validation failures add cases
    public enum Error: Swift::Error, Equatable {
        case invalidJSON(IETF.RFC.`8259`.Error)
        case notAnObject
        case missingParameter(String)
        case invalidParameter(String, reason: String)
        case issuerMismatch
    }
}

extension IETF.RFC.`8414`.Error: Swift.Hashable {}
