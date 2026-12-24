public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct SigningTime: Hashable {
        public var time: IETF.RFC.`5280`.Time

        public init(_ time: IETF.RFC.`5280`.Time) {
            self.time = time
        }
    }
}

extension IETF.RFC.`5652`.SigningTime: IETF.RFC.`5652`.Attributes.Value {
    public static var attributeType: ISO.`8824`.`1`.ObjectIdentifier { [1, 2, 840, 113_549, 1, 9, 5] }

    public init(derEncoded node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) {
        self.init(try IETF.RFC.`5280`.Time(derEncoded: node))
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        try coder.serialize(self.time)
    }
}
