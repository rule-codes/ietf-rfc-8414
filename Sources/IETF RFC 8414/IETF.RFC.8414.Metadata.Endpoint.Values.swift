extension IETF.RFC.`8414`.Metadata.Endpoint {
    public struct Values: Hashable, Sendable {
        public let authorization: String?
        public let token: String?
        public let registration: String?
        public let revocation: String?
        public let introspection: String?

        public init(
            authorization: String? = nil,
            token: String? = nil,
            registration: String? = nil,
            revocation: String? = nil,
            introspection: String? = nil
        ) {
            self.authorization = authorization
            self.token = token
            self.registration = registration
            self.revocation = revocation
            self.introspection = introspection
        }
    }
}
