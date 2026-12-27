extension IETF.RFC.`8414`.Metadata {
    public struct List: Swift::Sequence, Equatable, Sendable {
        let source: Source

        init(storage: [UInt8], extent: IETF.RFC.`8414`.Metadata.Extent) {
            source = .storage(storage, extent)
        }

        init(default list: Default) {
            source = .default(list)
        }
    }
}

extension IETF.RFC.`8414`.Metadata.List {

    public func makeIterator() -> Iterator {
        switch source {
        case .storage(_, let list): Iterator(source: source, index: list.start)
        case .default: Iterator(source: source, index: 0)
        }
    }

    public var count: Int {
        switch source {
        case .storage(let storage, let list):
            let bytes = storage.span
            var index = list.start
            var count = 0
            while IETF.RFC.`8414`.Metadata.Storage.next(bytes.part(0, list.end), &index) != nil { count += 1 }
            return count

        case .default(let list):
            return list.count
        }
    }

    public var isEmpty: Bool { count == 0 }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        var left = lhs.makeIterator()
        var right = rhs.makeIterator()
        while true {
            switch (left.element(), right.element()) {
            case (nil, nil): return true
            case (.some(let a), .some(let b)) where Entry.same(a, b): continue
            default: return false
            }
        }
    }

    public func contains(_ string: String) -> Bool {
        var iterator = makeIterator()
        while let element = iterator.element() {
            if Entry.same(element, .literal(string)) { return true }
        }
        return false
    }
}
