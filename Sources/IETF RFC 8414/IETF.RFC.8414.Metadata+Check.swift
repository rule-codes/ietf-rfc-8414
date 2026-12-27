extension IETF.RFC.`8414`.Metadata {
    func check() throws(IETF.RFC.`8414`.Error) {
        let bytes = storage.span
        guard let issuer = extent(.issuer) else { throw .missingParameter("issuer") }
        guard extent(.types) != nil else { throw .missingParameter("response_types_supported") }

        let shape = Shape(bytes.part(issuer.start, issuer.end))
        guard shape.isValid else { throw .invalidParameter("issuer", reason: "must be a URI") }
        guard shape.isHTTPS else { throw .invalidParameter("issuer", reason: "must use the https scheme") }
        guard shape.authority != nil else { throw .invalidParameter("issuer", reason: "must name a host") }
        guard shape.query == nil, shape.fragment == nil else {
            throw .invalidParameter("issuer", reason: "must have no query or fragment")
        }

        var index = issuer.end
        var ordinal = 1
        while let parameter = Parameter(rawValue: ordinal) {
            ordinal += 1
            guard let extent = Storage.next(bytes, &index), !parameter.isList else { continue }
            let shape = Shape(bytes.part(extent.start, extent.end))
            guard shape.isValid else { throw .invalidParameter(parameter.name, reason: "must be a URI") }
            if parameter == .jwks, !shape.isHTTPS {
                throw .invalidParameter("jwks_uri", reason: "must use the https scheme")
            }
        }

        let scopes = text(.scopes)
        index = scopes.start
        while let scope = Storage.next(bytes.part(0, scopes.end), &index) {
            guard Self.isScopeToken(bytes.part(scope.start, scope.end)) else {
                throw .invalidParameter("scopes_supported", reason: "must hold scope tokens of RFC 6749 section 3.3")
            }
        }
    }

    static func isScopeToken(_ bytes: Span<UInt8>) -> Bool {
        for index in bytes.indices {
            let byte = bytes[index]
            guard byte == 0x21 || (0x23...0x5B).contains(byte) || (0x5D...0x7E).contains(byte) else { return false }
        }
        return !bytes.isEmpty
    }
}
