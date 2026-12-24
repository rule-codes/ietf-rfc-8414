import Product_Macro

extension IETF.RFC.`8414`.Metadata.Endpoint {
    @Memberwise
    public struct Values: Hashable, Sendable {
        @Default(nil) public let authorization: String?
        @Default(nil) public let token: String?
        @Default(nil) public let registration: String?
        @Default(nil) public let revocation: String?
        @Default(nil) public let introspection: String?
    }
}
