public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public enum ContentInfo: Hashable {
        case signedData(IETF.RFC.`5652`.SignedData)
        case other(IETF.RFC.`5652`.ContentType, ISO.`8825`.`1`.`Any`)
    }
}

extension IETF.RFC.`5652`.ContentInfo {
    public var contentType: IETF.RFC.`5652`.ContentType {
        switch self {
        case .signedData: .signedData
        case .other(let type, _): type
        }
    }
}

extension IETF.RFC.`5652`.ContentInfo: IETF.RFC.`5652`.Readable {
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .sequence }

    init(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
            let type = try IETF.RFC.`5652`.ContentType(derEncoded: &nodes)
            return try ISO.`8825`.`1`.DER.explicitlyTagged(
                &nodes,
                tagNumber: 0,
                tagClass: .contextSpecific
            ) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) -> Self in
                type == .signedData
                    ? .signedData(try IETF.RFC.`5652`.SignedData(node, identifier: .sequence, by: rules))
                    : .other(type, ISO.`8825`.`1`.`Any`(derEncoded: node))
            }
        }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(self.contentType)
            try coder.serialize(
                explicitlyTaggedWithTagNumber: 0,
                tagClass: .contextSpecific
            ) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
                switch self {
                case .signedData(let data): try coder.serialize(data)
                case .other(_, let content): try coder.serialize(content)
                }
            }
        }
    }
}
