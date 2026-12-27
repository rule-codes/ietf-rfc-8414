extension IETF.RFC.`8414`.Metadata {
    public static let suffix = "oauth-authorization-server"

    public var location: String {
        let bytes = storage.span
        let issuer = text(.issuer)
        return Self.location(Shape(bytes.part(issuer.start, issuer.end)), capacity: issuer.end, suffix: Self.suffix)
    }

    public static func location(of issuer: String, suffix: String = suffix) throws(IETF.RFC.`8414`.Error) -> String {
        let shape = Shape(issuer.utf8.span)
        guard shape.isValid, shape.authority != nil else {
            throw .invalidParameter("issuer", reason: "must be an absolute https URI")
        }
        return location(shape, capacity: issuer.utf8.count, suffix: suffix)
    }

    static func location(_ shape: borrowing Shape, capacity: Int, suffix: String) -> String {
        var location = ""
        location.reserveCapacity(capacity &+ 13 &+ suffix.utf8.count)
        append(shape.scheme, to: &location)
        location.append("://")
        if let authority = shape.authority { append(authority, to: &location) }
        location.append("/.well-known/")
        location.append(suffix)
        append(shape.path.part(0, end(shape.path)), to: &location)
        return location
    }

    static func end(_ path: Span<UInt8>) -> Int {
        var end = 0
        for index in path.indices where path[index] != 0x2F { end = index + 1 }
        return end
    }

    static func append(_ bytes: Span<UInt8>, to string: inout String) {
        for index in bytes.indices { string.unicodeScalars.append(Unicode.Scalar(bytes[index])) }
    }
}
