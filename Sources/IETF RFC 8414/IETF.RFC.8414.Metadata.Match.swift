extension IETF.RFC.`8414`.Metadata {
    struct Match {
        let name: String
        var index: String.UTF8View.Index
        var isEqual = true
        var position = 0

        init(name: String) {
            self.name = name
            index = name.utf8.startIndex
        }
    }
}

extension IETF.RFC.`8414`.Metadata.Match: IETF.RFC.`8414`.Metadata.Sink {
    var isMatch: Bool { isEqual && index == name.utf8.endIndex }

    mutating func append(_ byte: UInt8) {
        guard isEqual, index != name.utf8.endIndex, name.utf8[index] == byte else {
            isEqual = false
            return
        }
        index = name.utf8.index(after: index)
    }

    mutating func patch(at position: Int, length: Int) {}
}
