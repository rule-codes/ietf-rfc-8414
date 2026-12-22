extension IETF.RFC.`8414`.Metadata {
    public static let suffix = "oauth-authorization-server"

    public var location: String {
        guard let issuer = range(.issuer), let location = Self.location(storage.span.extracting(issuer), suffix: Self.suffix) else {
            preconditionFailure("Checked metadata has an issuer with a host")
        }
        return location
    }

    public static func location(of issuer: String, suffix: String = suffix) throws(IETF.RFC.`8414`.Error) -> String {
        guard let location = location(issuer.utf8.span, suffix: suffix) else {
            throw .invalidParameter("issuer", reason: "must be an absolute https URI")
        }
        return location
    }

    static func location(_ issuer: Span<UInt8>, suffix: String) -> String? {
        guard let shape = Shape(issuer), let authority = shape.authority else { return nil }
        var path = shape.query?.lowerBound.advanced(by: -1) ?? shape.fragment?.lowerBound.advanced(by: -1) ?? issuer.count
        while path > authority.upperBound, issuer[path - 1] == 0x2F { path -= 1 }
        var location = ""
        location.reserveCapacity(path + 13 + suffix.utf8.count)
        for index in 0..<authority.upperBound { location.unicodeScalars.append(Unicode.Scalar(issuer[index])) }
        location.append("/.well-known/")
        location.append(suffix)
        for index in authority.upperBound..<path { location.unicodeScalars.append(Unicode.Scalar(issuer[index])) }
        return location
    }
}
