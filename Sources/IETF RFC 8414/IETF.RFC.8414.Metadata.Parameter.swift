extension IETF.RFC.`8414`.Metadata {
    enum Parameter: Int {
        case issuer
        case authorization
        case token
        case jwks
        case registration
        case scopes
        case types
        case modes
        case grants
        case authentication
        case revocation
        case introspection
        case challenge
    }
}

extension IETF.RFC.`8414`.Metadata.Parameter {
    static let count = 13

    var name: String {
        switch self {
        case .issuer: "issuer"
        case .authorization: "authorization_endpoint"
        case .token: "token_endpoint"
        case .jwks: "jwks_uri"
        case .registration: "registration_endpoint"
        case .scopes: "scopes_supported"
        case .types: "response_types_supported"
        case .modes: "response_modes_supported"
        case .grants: "grant_types_supported"
        case .authentication: "token_endpoint_auth_methods_supported"
        case .revocation: "revocation_endpoint"
        case .introspection: "introspection_endpoint"
        case .challenge: "code_challenge_methods_supported"
        }
    }

    var isList: Bool {
        switch self {
        case .scopes, .types, .modes, .grants, .authentication, .challenge: true
        default: false
        }
    }

    var isEmptyAbsent: Bool {
        self == .scopes || self == .challenge
    }
}
