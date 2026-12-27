extension IETF.RFC.`8414`.Metadata {
    struct Shape: ~Escapable {
        let scheme: Span<UInt8>
        let authority: Span<UInt8>?
        let path: Span<UInt8>
        let query: Span<UInt8>?
        let fragment: Span<UInt8>?

        @_lifetime(copy bytes)
        init(_ bytes: Span<UInt8>) {
            let colon = Self.count(bytes) { $0 != 0x3A }
            scheme = bytes.part(0, colon < bytes.count ? colon : 0)
            var rest = bytes.part(colon &+ 1, .max)

            if rest.count > 1, rest[0] == 0x2F, rest[1] == 0x2F {
                rest = rest.part(2, .max)
                let end = Self.count(rest) { $0 != 0x2F && $0 != 0x3F && $0 != 0x23 }
                authority = rest.part(0, end)
                rest = rest.part(end, .max)
            } else {
                authority = nil
            }

            let end = Self.count(rest) { $0 != 0x3F && $0 != 0x23 }
            path = rest.part(0, end)
            rest = rest.part(end, .max)
            if !rest.isEmpty, rest[0] == 0x3F {
                let end = Self.count(rest) { $0 != 0x23 }
                query = rest.part(1, end)
                rest = rest.part(end, .max)
            } else {
                query = nil
            }
            fragment = rest.isEmpty ? nil : rest.part(1, .max)
        }
    }
}

extension IETF.RFC.`8414`.Metadata.Shape {
    typealias Grammar = IETF.RFC.`3986`.Grammar

    var isHTTPS: Bool {
        scheme.count == 5 && scheme[0] | 0x20 == 0x68 && scheme[1] | 0x20 == 0x74 && scheme[2] | 0x20 == 0x74
            && scheme[3] | 0x20 == 0x70 && scheme[4] | 0x20 == 0x73
    }

    var isValid: Bool {
        guard !scheme.isEmpty, Grammar.isAlpha(scheme[0]), Self.count(scheme, Grammar.isSchemeChar) == scheme.count else { return false }
        if let authority, !Self.isAuthority(authority) { return false }
        guard Self.isValid(path, { Grammar.isPchar($0) || $0 == 0x2F }) else { return false }
        if let query, !Self.isValid(query, Grammar.isQueryOrFragmentChar) { return false }
        if let fragment, !Self.isValid(fragment, Grammar.isQueryOrFragmentChar) { return false }
        return true
    }

    static func count(_ bytes: Span<UInt8>, _ isInside: (UInt8) -> Bool) -> Int {
        for index in bytes.indices where !isInside(bytes[index]) { return index }
        return bytes.count
    }

    static func isValid(_ bytes: Span<UInt8>, _ allowed: (UInt8) -> Bool) -> Bool {
        var digits = 0
        for index in bytes.indices {
            let byte = bytes[index]
            if digits > 0 {
                guard Grammar.isHexDigit(byte) else { return false }
                digits -= 1
            } else if byte == 0x25 {
                digits = 2
            } else {
                guard allowed(byte) else { return false }
            }
        }
        return digits == 0
    }

    static func isAuthority(_ bytes: Span<UInt8>) -> Bool {
        var host = bytes
        var at = count(host) { $0 != 0x40 }
        while at < host.count {
            guard isValid(host.part(0, at), Grammar.isUserinfoChar) else { return false }
            host = host.part(at &+ 1, .max)
            at = count(host) { $0 != 0x40 }
        }
        host = host.part(0, port(host))
        guard !host.isEmpty else { return false }
        guard host[0] == 0x5B else { return isValid(host, Grammar.isRegNameChar) }
        let literal = host.part(1, .max)
        let end = count(literal) { $0 != 0x5D }
        guard literal.part(end, .max).count == 1 else { return false }
        return isValid(literal.part(0, end)) { Grammar.isUnreserved($0) || Grammar.isSubDelim($0) || $0 == 0x3A }
    }

    static func port(_ host: Span<UInt8>) -> Int {
        var end = host.count
        for index in host.indices where !(0x30...0x39).contains(host[index]) {
            end = host[index] == 0x3A ? index : host.count
        }
        return end
    }
}
