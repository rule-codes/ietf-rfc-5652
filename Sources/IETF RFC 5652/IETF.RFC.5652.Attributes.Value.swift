public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652`.Attributes {
    public protocol Value: ISO.`8825`.`1`.DER.Parseable, ISO.`8825`.`1`.DER.Serializable where ASN1Failure == ISO.`8824`.`1`.Error {
        static var attributeType: ISO.`8824`.`1`.ObjectIdentifier { get }
    }
}
