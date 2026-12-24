public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public enum RevocationInfoChoice: Hashable {
        case crl(IETF.RFC.`5280`.CertificateList)
        case other(ISO.`8825`.`1`.`Any`)
    }
}

extension IETF.RFC.`5652`.RevocationInfoChoice: ISO.`8825`.`1`.DER.Parseable, ISO.`8825`.`1`.DER.Serializable {
    public init(derEncoded node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) {
        self =
            if node.identifier == ISO.`8824`.`1`.Identifier(tagWithNumber: 1, tagClass: .contextSpecific) {
                .other(ISO.`8825`.`1`.`Any`(derEncoded: node))
            } else {
                .crl(try IETF.RFC.`5280`.CertificateList(derEncoded: node))
            }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        switch self {
        case .crl(let list): try coder.serialize(list)
        case .other(let value): try coder.serialize(value)
        }
    }
}
