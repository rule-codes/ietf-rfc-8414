internal import Byte

extension IETF.RFC.`8414`.Metadata {
    enum Escape {}
}

extension IETF.RFC.`8414`.Metadata.Escape {
    static func unescape<S: IETF.RFC.`8414`.Metadata.Output>(_ bytes: Span<Byte>, into sink: inout S) {
        var isEscaped = false
        var digits = 0
        var unit: UInt32 = 0
        var high: UInt32?
        for index in bytes.indices {
            let byte = bytes[index].underlying
            if digits > 0 {
                digits -= 1
                unit = unit << 4 | UInt32((byte & 0x0F) &+ (byte >> 6) &* 9)
                guard digits == 0 else { continue }
                if (0xD800..<0xDC00).contains(unit) {
                    high = unit
                } else {
                    if let first = high { unit = 0x10000 &+ ((first & 0x3FF) << 10 | unit & 0x3FF) }
                    high = nil
                    append(unit, into: &sink)
                }
            } else if isEscaped {
                isEscaped = false
                if byte == 0x75 {
                    digits = 4
                    unit = 0
                } else {
                    sink.append(unescaped(byte))
                }
            } else if byte == 0x5C {
                isEscaped = true
            } else {
                sink.append(byte)
            }
        }
    }

    static func append<S: IETF.RFC.`8414`.Metadata.Output>(_ scalar: UInt32, into sink: inout S) {
        UTF8.encode(Unicode.Scalar(scalar) ?? "\u{FFFD}") { sink.append($0) }
    }

    static func unescaped(_ byte: UInt8) -> UInt8 {
        switch byte {
        case 0x62: 0x08
        case 0x66: 0x0C
        case 0x6E: 0x0A
        case 0x72: 0x0D
        case 0x74: 0x09
        default: byte
        }
    }

    static func string<S: IETF.RFC.`8414`.Metadata.Output>(_ bytes: Span<UInt8>, into sink: inout S) {
        sink.append(0x22)
        for index in bytes.indices {
            let byte = bytes[index]
            switch byte {
            case 0x22, 0x5C:
                sink.append(0x5C)
                sink.append(byte)

            case ..<0x20:
                sink.append(contentsOf: "\\u00")
                sink.append(digit(byte >> 4))
                sink.append(digit(byte & 0x0F))

            default:
                sink.append(byte)
            }
        }
        sink.append(0x22)
    }

    static func digit(_ value: UInt8) -> UInt8 {
        value < 10 ? 0x30 + value : 0x57 &+ value
    }
}
