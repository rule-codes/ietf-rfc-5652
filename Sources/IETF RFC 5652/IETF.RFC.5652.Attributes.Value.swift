public import ISO_8824
public import ISO_8825

extension IETF.RFC.`5652`.Attributes {
    public protocol Value: ISO.`8825`.DER.Parseable, ISO.`8825`.DER.Serializable {
        static var attributeType: ISO.`8824`.ObjectIdentifier { get }
    }
}
