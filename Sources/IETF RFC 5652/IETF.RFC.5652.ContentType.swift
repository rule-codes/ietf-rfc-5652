public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct ContentType: Hashable {
        public var identifier: ISO.`8824`.`1`.ObjectIdentifier

        public init(_ identifier: ISO.`8824`.`1`.ObjectIdentifier) {
            self.identifier = identifier
        }
    }
}

extension IETF.RFC.`5652`.ContentType {
    public static let data = Self([1, 2, 840, 113_549, 1, 7, 1])

    public static let signedData = Self([1, 2, 840, 113_549, 1, 7, 2])
}

extension IETF.RFC.`5652`.ContentType: IETF.RFC.`5652`.Attributes.Value {
    public static var attributeType: ISO.`8824`.`1`.ObjectIdentifier { [1, 2, 840, 113_549, 1, 9, 3] }

    public init(derEncoded node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) {
        self.init(try ISO.`8824`.`1`.ObjectIdentifier(derEncoded: node))
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        try coder.serialize(self.identifier)
    }
}
