public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct Attributes: Hashable {
        public var elements: [IETF.RFC.`5280`.Attribute]

        public init(_ elements: [IETF.RFC.`5280`.Attribute] = []) {
            self.elements = elements
        }
    }
}

extension IETF.RFC.`5652`.Attributes {
    public func value<Value: IETF.RFC.`5652`.Attributes.Value>(of type: Value.Type = Value.self) throws(Error) -> Value {
        guard let value = try self.optional(type) else { throw .missing(Value.attributeType) }
        return value
    }

    public func optional<Value: IETF.RFC.`5652`.Attributes.Value>(_ type: Value.Type = Value.self) throws(Error) -> Value? {
        let matches = self.elements.filter { $0.type == Value.attributeType }
        guard let attribute = matches.first else { return nil }
        guard matches.count == 1 else { throw .repeated(Value.attributeType) }
        guard let value = attribute.values.first, attribute.values.count == 1 else {
            throw .malformed(Value.attributeType)
        }
        do throws(ISO.`8824`.`1`.Error) {
            return try Value(asn1Any: value)
        } catch {
            throw .malformed(Value.attributeType)
        }
    }

    public mutating func append(_ value: some IETF.RFC.`5652`.Attributes.Value) throws(ISO.`8824`.`1`.Error) {
        self.elements.append(
            IETF.RFC.`5280`.Attribute(type: type(of: value).attributeType, values: [try ISO.`8825`.`1`.`Any`(erasing: value)])
        )
    }
}

extension IETF.RFC.`5652`.Attributes: IETF.RFC.`5652`.Readable {
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .set }

    init(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        self.elements = try rules.set(node, identifier: identifier) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in
            try ISO.`8825`.`1`.DER.sequence(node, identifier: .sequence) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
                IETF.RFC.`5280`.Attribute(
                    type: try ISO.`8824`.`1`.ObjectIdentifier(derEncoded: &nodes),
                    values: try rules.set(IETF.RFC.`5652`.next(&nodes)) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in
                        ISO.`8825`.`1`.`Any`(derEncoded: node)
                    }
                )
            }
        }
        guard !self.elements.isEmpty else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "A set of attributes holds at least one")
        }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.serializeSetOf(self.elements, identifier: identifier)
    }
}
