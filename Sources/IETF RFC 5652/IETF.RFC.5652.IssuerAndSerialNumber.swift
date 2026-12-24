public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct IssuerAndSerialNumber: Hashable {
        public var issuer: IETF.RFC.`5280`.Name

        public var serialNumber: IETF.RFC.`5280`.Certificate.SerialNumber

        public init(issuer: IETF.RFC.`5280`.Name, serialNumber: IETF.RFC.`5280`.Certificate.SerialNumber) {
            self.issuer = issuer
            self.serialNumber = serialNumber
        }
    }
}

extension IETF.RFC.`5652`.IssuerAndSerialNumber: ISO.`8825`.`1`.DER.ImplicitlyTaggable {
    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .sequence }

    public init(derEncoded node: ISO.`8825`.`1`.Node, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
            Self(
                issuer: try IETF.RFC.`5280`.Name(derEncoded: &nodes),
                serialNumber: try IETF.RFC.`5280`.Certificate.SerialNumber(derEncoded: &nodes)
            )
        }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(self.issuer)
            try coder.serialize(self.serialNumber)
        }
    }
}
