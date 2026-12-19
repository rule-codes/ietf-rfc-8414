extension IETF.RFC.`8414`.Metadata.Response {
    public struct Values: Hashable, Sendable {
        public let types: [String]
        public let modes: [String]?

        public init(types: [String], modes: [String]? = nil) {
            self.types = types
            self.modes = modes
        }
    }
}
