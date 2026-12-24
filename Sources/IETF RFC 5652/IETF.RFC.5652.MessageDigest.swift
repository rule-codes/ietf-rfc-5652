public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct MessageDigest: Hashable {
        public var octets: [UInt8]

        public init(_ octets: [UInt8]) {
            self.octets = octets
        }
    }
}

extension IETF.RFC.`5652`.MessageDigest: IETF.RFC.`5652`.Attributes.Value {
    public static var attributeType: ISO.`8824`.`1`.ObjectIdentifier { [1, 2, 840, 113_549, 1, 9, 4] }

    public init(derEncoded node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) {
        self.init(try IETF.RFC.`5652`.Rules.distinguished.octets(node))
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        try coder.serialize(ISO.`8824`.`1`.OctetString(contentBytes: ArraySlice(self.octets)))
    }
}
