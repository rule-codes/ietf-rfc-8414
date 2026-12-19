extension IETF.RFC.`8414`.Metadata {
    struct Values {
        let issuer: String
        let endpoint: Endpoint.Values
        let jwks: String?
        let scopes: [String]
        let response: Response.Values
        let grants: [String]?
        let authentication: [String]?
        let challenge: [String]
    }
}

extension IETF.RFC.`8414`.Metadata.Values {
    func fill<S: IETF.RFC.`8414`.Metadata.Sink>(_ sink: inout S) {
        var ordinal = 0
        while let parameter = IETF.RFC.`8414`.Metadata.Parameter(rawValue: ordinal) {
            switch parameter {
            case .issuer: Self.write(issuer, &sink)
            case .authorization: Self.write(endpoint.authorization, &sink)
            case .token: Self.write(endpoint.token, &sink)
            case .jwks: Self.write(jwks, &sink)
            case .registration: Self.write(endpoint.registration, &sink)
            case .scopes: Self.write(scopes.isEmpty ? nil : scopes, &sink)
            case .types: Self.write(response.types, &sink)
            case .modes: Self.write(response.modes, &sink)
            case .grants: Self.write(grants, &sink)
            case .authentication: Self.write(authentication, &sink)
            case .revocation: Self.write(endpoint.revocation, &sink)
            case .introspection: Self.write(endpoint.introspection, &sink)
            case .challenge: Self.write(challenge.isEmpty ? nil : challenge, &sink)
            }
            ordinal += 1
        }
    }

    static func write<S: IETF.RFC.`8414`.Metadata.Sink>(_ string: String?, _ sink: inout S) {
        IETF.RFC.`8414`.Metadata.Storage.entry(&sink) { (sink: inout S) -> Bool in
            guard let string else { return false }
            sink.append(contentsOf: string)
            return true
        }
    }

    static func write<S: IETF.RFC.`8414`.Metadata.Sink>(_ strings: [String]?, _ sink: inout S) {
        IETF.RFC.`8414`.Metadata.Storage.entry(&sink) { (sink: inout S) -> Bool in
            guard let strings else { return false }
            for string in strings {
                IETF.RFC.`8414`.Metadata.Storage.element(&sink) { (sink: inout S) in
                    sink.append(contentsOf: string)
                }
            }
            return true
        }
    }
}
