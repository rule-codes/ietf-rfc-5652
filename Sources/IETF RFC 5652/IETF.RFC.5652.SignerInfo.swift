public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct SignerInfo: Hashable {
        public let version: IETF.RFC.`5652`.Version

        public let sid: IETF.RFC.`5652`.SignerIdentifier

        public let digestAlgorithm: IETF.RFC.`5280`.AlgorithmIdentifier

        public let signedAttrs: IETF.RFC.`5652`.Attributes?

        public let signatureAlgorithm: IETF.RFC.`5280`.AlgorithmIdentifier

        public let signature: [UInt8]

        public var unsignedAttrs: IETF.RFC.`5652`.Attributes?
    }
}

extension IETF.RFC.`5652`.SignerInfo {
    static let signedAttributes = ISO.`8824`.`1`.Identifier(tagWithNumber: 0, tagClass: .contextSpecific)

    static let unsignedAttributes = ISO.`8824`.`1`.Identifier(tagWithNumber: 1, tagClass: .contextSpecific)
}

extension IETF.RFC.`5652`.SignerInfo: IETF.RFC.`5652`.Readable {
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .sequence }

    init(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
            Self(
                version: try IETF.RFC.`5652`.Version(&nodes),
                sid: try IETF.RFC.`5652`.SignerIdentifier(IETF.RFC.`5652`.next(&nodes), by: rules),
                digestAlgorithm: try IETF.RFC.`5280`.AlgorithmIdentifier(derEncoded: &nodes),
                signedAttrs: try Self.attributes(&nodes, tagged: Self.signedAttributes, by: rules),
                signatureAlgorithm: try IETF.RFC.`5280`.AlgorithmIdentifier(derEncoded: &nodes),
                signature: try rules.octets(IETF.RFC.`5652`.next(&nodes)),
                unsignedAttrs: try Self.attributes(&nodes, tagged: Self.unsignedAttributes, by: rules)
            )
        }
    }

    static func attributes(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagged identifier: ISO.`8824`.`1`.Identifier,
        by rules: IETF.RFC.`5652`.Rules
    ) throws(ISO.`8824`.`1`.Error) -> IETF.RFC.`5652`.Attributes? {
        try ISO.`8825`.`1`.DER.optionalImplicitlyTagged(
            &nodes,
            tagNumber: identifier.tagNumber,
            tagClass: identifier.tagClass
        ) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in try IETF.RFC.`5652`.Attributes(node, identifier: identifier, by: rules) }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(self.version.rawValue)
            try coder.serialize(self.sid)
            try coder.serialize(self.digestAlgorithm)
            try coder.serializeOptionalImplicitlyTagged(self.signedAttrs, withIdentifier: Self.signedAttributes)
            try coder.serialize(self.signatureAlgorithm)
            try coder.serialize(ISO.`8824`.`1`.OctetString(contentBytes: ArraySlice(self.signature)))
            try coder.serializeOptionalImplicitlyTagged(self.unsignedAttrs, withIdentifier: Self.unsignedAttributes)
        }
    }
}
