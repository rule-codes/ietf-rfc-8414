extension IETF.RFC.`8414`.Metadata.List {
    enum Default: Sendable {
        case modes
        case grants
        case methods
    }
}

extension IETF.RFC.`8414`.Metadata.List.Default {
    var count: Int { self == .methods ? 1 : 2 }

    func element(_ index: Int) -> String {
        switch (self, index) {
        case (.modes, 0): "query"
        case (.modes, _): "fragment"
        case (.grants, 0): "authorization_code"
        case (.grants, _): "implicit"
        case (.methods, _): "client_secret_basic"
        }
    }
}
