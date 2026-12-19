extension IETF.RFC.`8414`.Metadata {
    public struct Supported: Hashable, Sendable {
        public let modes: [String]
        public let grants: [String]
        public let methods: [String]

        public init(modes: [String], grants: [String], methods: [String]) {
            self.modes = modes
            self.grants = grants
            self.methods = methods
        }
    }
}

extension IETF.RFC.`8414`.Metadata.Supported {

    public static let `default` = Self(
        modes: ["query", "fragment"],
        grants: ["authorization_code", "implicit"],
        methods: ["client_secret_basic"]
    )
}
