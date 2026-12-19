extension IETF.RFC.`8414`.Metadata {
    public struct List: Swift::Sequence, Equatable, Sendable {
        let source: Source

        init() {
            source = .storage([], 0..<0)
        }

        init(storage: [UInt8], range: Range<Int>) {
            source = .storage(storage, range)
        }

        init(default list: Default) {
            source = .default(list)
        }
    }
}

extension IETF.RFC.`8414`.Metadata.List {

    public func makeIterator() -> Iterator {
        switch source {
        case .storage(_, let range): Iterator(source: source, index: range.lowerBound)
        case .default: Iterator(source: source, index: 0)
        }
    }

    public var count: Int {
        switch source {
        case .storage(let storage, let range):
            var index = range.lowerBound
            var count = 0
            while index < range.upperBound {
                index += 4 + IETF.RFC.`8414`.Metadata.Storage.length(at: index, in: storage)
                count += 1
            }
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
