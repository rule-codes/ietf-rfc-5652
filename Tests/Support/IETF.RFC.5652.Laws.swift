public import IETF_RFC_5652

extension IETF.RFC.`5652` {

    public enum Laws {}
}

extension IETF.RFC.`5652`.Laws {

    public static func value<Value: IETF.RFC.`5652`.Attributes.Value & Equatable>(
        _ value: Value
    ) throws(IETF.RFC.`5652`.Attributes.Error) -> Bool {
        var attributes = IETF.RFC.`5652`.Attributes()
        do {
            try attributes.append(value)
        } catch {
            throw .malformed(Value.attributeType)
        }
        return try attributes.value(of: Value.self) == value
    }
}
