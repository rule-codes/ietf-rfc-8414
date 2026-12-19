extension IETF.RFC.`8414`.Metadata {
    public struct Endpoint: Hashable, Sendable {
        public let authorization: IETF.RFC.`3986`.URI?
        public let token: IETF.RFC.`3986`.URI?
        public let registration: IETF.RFC.`3986`.URI?
        public let revocation: IETF.RFC.`3986`.URI?
        public let introspection: IETF.RFC.`3986`.URI?

        public init(
            authorization: IETF.RFC.`3986`.URI? = nil,
            token: IETF.RFC.`3986`.URI? = nil,
            registration: IETF.RFC.`3986`.URI? = nil,
            revocation: IETF.RFC.`3986`.URI? = nil,
            introspection: IETF.RFC.`3986`.URI? = nil
        ) {
            self.authorization = authorization
            self.token = token
            self.registration = registration
            self.revocation = revocation
            self.introspection = introspection
        }
    }
}
