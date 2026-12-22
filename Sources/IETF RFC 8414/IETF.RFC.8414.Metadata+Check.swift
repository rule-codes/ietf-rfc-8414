extension IETF.RFC.`8414`.Metadata {
    func check() throws(IETF.RFC.`8414`.Error) {
        let bytes = storage.span
        guard let issuer = range(.issuer) else { throw .missingParameter("issuer") }
        guard range(.types) != nil else { throw .missingParameter("response_types_supported") }

        let span = bytes.extracting(issuer)
        guard let shape = Shape(span) else { throw .invalidParameter("issuer", reason: "must be a URI") }
        guard shape.isHTTPS(span) else { throw .invalidParameter("issuer", reason: "must use the https scheme") }
        guard shape.authority != nil else { throw .invalidParameter("issuer", reason: "must name a host") }
        guard shape.query == nil, shape.fragment == nil else {
            throw .invalidParameter("issuer", reason: "must have no query or fragment")
        }

        var ordinal = Parameter.issuer.rawValue + 1
        while let parameter = Parameter(rawValue: ordinal) {
            ordinal += 1
            guard !parameter.isList, let range = range(parameter) else { continue }
            let span = bytes.extracting(range)
            guard let shape = Shape(span) else { throw .invalidParameter(parameter.name, reason: "must be a URI") }
            if parameter == .jwks, !shape.isHTTPS(span) {
                throw .invalidParameter("jwks_uri", reason: "must use the https scheme")
            }
        }

        if let scopes = range(.scopes) {
            var index = scopes.lowerBound
            while index < scopes.upperBound {
                let start = index + 4
                index = start + Storage.length(at: index, in: storage)
                guard start < index, Self.isScopeToken(bytes.extracting(start..<index)) else {
                    throw .invalidParameter("scopes_supported", reason: "must hold scope tokens of RFC 6749 section 3.3")
                }
            }
        }
    }

    static func isScopeToken(_ bytes: Span<UInt8>) -> Bool {
        for index in bytes.indices {
            let byte = bytes[index]
            guard byte == 0x21 || (0x23...0x5B).contains(byte) || (0x5D...0x7E).contains(byte) else { return false }
        }
        return true
    }
}
