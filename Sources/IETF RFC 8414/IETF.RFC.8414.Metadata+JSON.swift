extension IETF.RFC.`8414`.Metadata {
    public init(json object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`8414`.Error) {
        var count = Storage.Count()
        try Self.fill(&count, object)
        var storage: [UInt8] = []
        storage.reserveCapacity(count.position)
        try Self.fill(&storage, object)
        try self.init(checking: storage)
    }

    static func fill<S: Sink>(_ sink: inout S, _ object: IETF.RFC.`8259`.Object) throws(IETF.RFC.`8414`.Error) {
        var ordinal = 0
        while let parameter = Parameter(rawValue: ordinal) {
            ordinal += 1
            guard let value = object[parameter.name], !value.isNull else {
                Storage.absent(&sink)
                continue
            }
            guard parameter.isList else {
                guard let string = value.string else {
                    throw .invalidParameter(parameter.name, reason: "must be a JSON string")
                }
                Storage.text(string, &sink)
                continue
            }
            guard let array = value.array else {
                throw .invalidParameter(parameter.name, reason: "must be a JSON array of strings")
            }
            if array.isEmpty, parameter.isEmptyAbsent {
                Storage.absent(&sink)
                continue
            }
            let header = Storage.header(&sink)
            for element in array {
                guard let string = element.string else {
                    throw .invalidParameter(parameter.name, reason: "must be a JSON array of strings")
                }
                Storage.text(string, &sink)
            }
            sink.patch(at: header)
        }
    }
}
