extension IETF.RFC.`8414`.Metadata.List {
    enum Entry {
        case bytes(ArraySlice<UInt8>)
        case literal(String)
    }
}

extension IETF.RFC.`8414`.Metadata.List.Entry {
    static func same(_ lhs: Self, _ rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.bytes(let a), .bytes(let b)): a.elementsEqual(b)
        case (.bytes(let a), .literal(let b)), (.literal(let b), .bytes(let a)): a.count == b.utf8.count && a.elementsEqual(b.utf8)
        case (.literal(let a), .literal(let b)): a.utf8.elementsEqual(b.utf8)
        }
    }
}
