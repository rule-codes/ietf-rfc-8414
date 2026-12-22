internal import Byte

extension IETF.RFC.`8414`.Metadata {
    enum Escape {}
}

extension IETF.RFC.`8414`.Metadata.Escape {
    static func unescape<S: IETF.RFC.`8414`.Metadata.Output>(
        _ bytes: borrowing Span<Byte>,
        _ range: Range<Int>,
        into sink: inout S
    ) {
        var index = range.lowerBound
        while index < range.upperBound {
            let byte = bytes[index].underlying
            guard byte == 0x5C, index + 1 < range.upperBound else {
                sink.append(byte)
                index += 1
                continue
            }
            let escaped = bytes[index + 1].underlying
            index += 2
            switch escaped {
            case 0x62: sink.append(0x08)
            case 0x66: sink.append(0x0C)
            case 0x6E: sink.append(0x0A)
            case 0x72: sink.append(0x0D)
            case 0x74: sink.append(0x09)

            case 0x75:
                var scalar = hex(bytes, index, range.upperBound)
                index += 4
                if (0xD800..<0xDC00).contains(scalar), index + 6 <= range.upperBound,
                    bytes[index].underlying == 0x5C, bytes[index + 1].underlying == 0x75
                {
                    let low = hex(bytes, index + 2, range.upperBound)
                    if (0xDC00..<0xE000).contains(low) {
                        scalar = 0x10000 + ((scalar - 0xD800) << 10) + (low - 0xDC00)
                        index += 6
                    }
                }
                if (0xD800..<0xE000).contains(scalar) { scalar = 0xFFFD }
                utf8(scalar, into: &sink)

            default: sink.append(escaped)
            }
        }
    }

    static func hex(_ bytes: borrowing Span<Byte>, _ index: Int, _ end: Int) -> UInt32 {
        var value: UInt32 = 0
        for position in index..<min(index + 4, end) {
            let byte = bytes[position].underlying
            let digit: UInt8 =
                switch byte {
                case 0x30...0x39: byte - 0x30
                case 0x41...0x46: byte - 0x37
                case 0x61...0x66: byte - 0x57
                default: 0
                }
            value = value << 4 | UInt32(digit)
        }
        return value
    }

    static func utf8<S: IETF.RFC.`8414`.Metadata.Output>(_ scalar: UInt32, into sink: inout S) {
        switch scalar {
        case ..<0x80:
            sink.append(UInt8(scalar))

        case ..<0x800:
            sink.append(UInt8(0xC0 | scalar >> 6))
            sink.append(UInt8(0x80 | scalar & 0x3F))

        case ..<0x10000:
            sink.append(UInt8(0xE0 | scalar >> 12))
            sink.append(UInt8(0x80 | scalar >> 6 & 0x3F))
            sink.append(UInt8(0x80 | scalar & 0x3F))

        default:
            sink.append(UInt8(0xF0 | scalar >> 18))
            sink.append(UInt8(0x80 | scalar >> 12 & 0x3F))
            sink.append(UInt8(0x80 | scalar >> 6 & 0x3F))
            sink.append(UInt8(0x80 | scalar & 0x3F))
        }
    }

    static func escape<S: IETF.RFC.`8414`.Metadata.Output>(_ bytes: ArraySlice<UInt8>, into sink: inout S) {
        for byte in bytes {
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
    }

    static func digit(_ value: UInt8) -> UInt8 {
        value < 10 ? 0x30 + value : 0x57 + value
    }
}
