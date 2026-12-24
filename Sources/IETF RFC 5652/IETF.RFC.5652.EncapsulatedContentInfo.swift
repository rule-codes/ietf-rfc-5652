public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct EncapsulatedContentInfo: Hashable {
        public var eContentType: IETF.RFC.`5652`.ContentType

        public var eContent: [UInt8]?

        public init(eContentType: IETF.RFC.`5652`.ContentType = .data, eContent: [UInt8]?) {
            self.eContentType = eContentType
            self.eContent = eContent
        }
    }
}

extension IETF.RFC.`5652`.EncapsulatedContentInfo: IETF.RFC.`5652`.Readable {
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .sequence }

    init(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
            Self(
                eContentType: try IETF.RFC.`5652`.ContentType(derEncoded: &nodes),
                eContent: try ISO.`8825`.`1`.DER.optionalExplicitlyTagged(
                    &nodes,
                    tagNumber: 0,
                    tagClass: .contextSpecific
                ) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in try rules.octets(node) }
            )
        }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(self.eContentType)
            if let eContent = self.eContent {
                try coder.serialize(
                    ISO.`8824`.`1`.OctetString(contentBytes: ArraySlice(eContent)),
                    explicitlyTaggedWithTagNumber: 0,
                    tagClass: .contextSpecific
                )
            }
        }
    }
}
