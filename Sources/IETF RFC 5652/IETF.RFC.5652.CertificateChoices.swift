public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public enum CertificateChoices: Hashable {
        case certificate(IETF.RFC.`5280`.Certificate)
        case extendedCertificate(ISO.`8825`.`1`.`Any`)
        case v1AttrCert(ISO.`8825`.`1`.`Any`)
        case v2AttrCert(ISO.`8825`.`1`.`Any`)
        case other(ISO.`8825`.`1`.`Any`)
    }
}

extension IETF.RFC.`5652`.CertificateChoices: ISO.`8825`.`1`.DER.Parseable, ISO.`8825`.`1`.DER.Serializable {
    public init(derEncoded node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) {
        guard node.identifier.tagClass == .contextSpecific else {
            self = .certificate(try IETF.RFC.`5280`.Certificate(derEncoded: node))
            return
        }
        let value = ISO.`8825`.`1`.`Any`(derEncoded: node)
        self =
            switch node.identifier.tagNumber {
            case 0: .extendedCertificate(value)
            case 1: .v1AttrCert(value)
            case 2: .v2AttrCert(value)
            case 3: .other(value)
            default: throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
            }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        switch self {
        case .certificate(let certificate):
            try coder.serialize(certificate)

        case .extendedCertificate(let value), .v1AttrCert(let value), .v2AttrCert(let value), .other(let value):
            try coder.serialize(value)
        }
    }
}
