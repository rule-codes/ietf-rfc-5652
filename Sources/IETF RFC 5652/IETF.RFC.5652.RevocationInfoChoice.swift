public import IETF_RFC_5280
public import ISO_8824
public import ISO_8825

extension IETF.RFC.`5652` {
    @frozen public enum RevocationInfoChoice: Hashable {
        case crl(IETF.RFC.`5280`.CertificateList)
        case other(ISO.`8825`.`Any`)
    }
}

extension IETF.RFC.`5652`.RevocationInfoChoice: ISO.`8825`.DER.Parseable, ISO.`8825`.DER.Serializable {
    public init(derEncoded node: ISO.`8825`.Node) throws(ISO.`8824`.Error) {
        self =
            if node.identifier == ISO.`8824`.Identifier(tagWithNumber: 1, tagClass: .contextSpecific) {
                .other(ISO.`8825`.`Any`(derEncoded: node))
            } else {
                .crl(try IETF.RFC.`5280`.CertificateList(derEncoded: node))
            }
    }

    public func serialize(into coder: inout ISO.`8825`.DER.Serializer) throws(ISO.`8824`.Error) {
        switch self {
        case .crl(let list): try coder.serialize(list)
        case .other(let value): try coder.serialize(value)
        }
    }
}
