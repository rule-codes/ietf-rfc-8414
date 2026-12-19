extension IETF.RFC.`8414`.Metadata {
    struct Shape {
        let scheme: Range<Int>
        let authority: Range<Int>?
        let query: Range<Int>?
        let fragment: Range<Int>?
    }
}

extension IETF.RFC.`8414`.Metadata.Shape {
    typealias Grammar = IETF.RFC.`3986`.Grammar

    init?(_ bytes: Span<UInt8>) {
        let end = bytes.count
        var index = 0
        while index < end, bytes[index] != 0x3A { index += 1 }
        guard index > 0, index < end, Grammar.isAlpha(bytes[0]) else { return nil }
        for position in 1..<index where !Grammar.isSchemeChar(bytes[position]) { return nil }
        scheme = 0..<index
        index += 1

        if index + 1 < end, bytes[index] == 0x2F, bytes[index + 1] == 0x2F {
            let start = index + 2
            index = start
            while index < end, bytes[index] != 0x2F, bytes[index] != 0x3F, bytes[index] != 0x23 { index += 1 }
            guard Self.isAuthority(bytes, start..<index) else { return nil }
            authority = start..<index
        } else {
            authority = nil
        }

        let path = index
        while index < end, bytes[index] != 0x3F, bytes[index] != 0x23 { index += 1 }
        guard Self.isValid(bytes, path..<index, { Grammar.isPchar($0) || $0 == 0x2F }) else { return nil }

        if index < end, bytes[index] == 0x3F {
            let start = index + 1
            index = start
            while index < end, bytes[index] != 0x23 { index += 1 }
            guard Self.isValid(bytes, start..<index, Grammar.isQueryOrFragmentChar) else { return nil }
            query = start..<index
        } else {
            query = nil
        }

        if index < end {
            guard Self.isValid(bytes, (index + 1)..<end, Grammar.isQueryOrFragmentChar) else { return nil }
            fragment = (index + 1)..<end
        } else {
            fragment = nil
        }
    }

    func isHTTPS(_ bytes: Span<UInt8>) -> Bool {
        guard scheme.count == 5 else { return false }
        var index = 0
        for letter in "https".utf8 {
            guard bytes[scheme.lowerBound + index] | 0x20 == letter else { return false }
            index += 1
        }
        return true
    }

    static func isValid(_ bytes: Span<UInt8>, _ range: Range<Int>, _ allowed: (UInt8) -> Bool) -> Bool {
        var index = range.lowerBound
        while index < range.upperBound {
            if bytes[index] == 0x25 {
                guard index + 2 < range.upperBound,
                    Grammar.isHexDigit(bytes[index + 1]), Grammar.isHexDigit(bytes[index + 2])
                else { return false }
                index += 3
            } else {
                guard allowed(bytes[index]) else { return false }
                index += 1
            }
        }
        return true
    }

    static func isAuthority(_ bytes: Span<UInt8>, _ range: Range<Int>) -> Bool {
        var start = range.lowerBound
        var index = range.lowerBound
        while index < range.upperBound {
            if bytes[index] == 0x40 {
                guard isValid(bytes, start..<index, Grammar.isUserinfoChar) else { return false }
                start = index + 1
            }
            index += 1
        }
        var end = range.upperBound
        index = end
        while index > start {
            index -= 1
            let byte = bytes[index]
            if byte == 0x3A {
                end = index
                break
            }
            guard byte >= 0x30, byte <= 0x39 else { break }
        }
        guard start < end else { return false }
        if bytes[start] == 0x5B {
            guard bytes[end - 1] == 0x5D else { return false }
            return isValid(bytes, (start + 1)..<(end - 1)) { Grammar.isUnreserved($0) || Grammar.isSubDelim($0) || $0 == 0x3A }
        }
        return isValid(bytes, start..<end, Grammar.isRegNameChar)
    }
}
