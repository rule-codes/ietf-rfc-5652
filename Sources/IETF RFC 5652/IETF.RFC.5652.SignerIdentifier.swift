public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public enum SignerIdentifier: Hashable {
        case issuerAndSerialNumber(IETF.RFC.`5652`.IssuerAndSerialNumber)
        case subjectKeyIdentifier(IETF.RFC.`5280`.SubjectKeyIdentifier)
    }
}

extension IETF.RFC.`5652`.SignerIdentifier {
    static let keyIdentifier = ISO.`8824`.`1`.Identifier(tagWithNumber: 0, tagClass: .contextSpecific)

    var version: IETF.RFC.`5652`.Version {
        switch self {
        case .issuerAndSerialNumber: .v1
        case .subjectKeyIdentifier: .v3
        }
    }

    public func identifies(_ certificate: IETF.RFC.`5280`.Certificate) -> Bool {
        let tbs = certificate.tbsCertificate
        switch self {
        case .issuerAndSerialNumber(let name):
            return name.issuer.matches(tbs.issuer) && name.serialNumber == tbs.serialNumber

        case .subjectKeyIdentifier(let key):
            return tbs.extensions.contains { (candidate: IETF.RFC.`5280`.Extension) in
                do throws(ISO.`8824`.`1`.Error) {
                    return try IETF.RFC.`5280`.SubjectKeyIdentifier(candidate) == key
                } catch {
                    return false
                }
            }
        }
    }
}

extension IETF.RFC.`5652`.SignerIdentifier: ISO.`8825`.`1`.DER.Serializable {
    init(_ node: ISO.`8825`.`1`.Node, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        self =
            if node.identifier == Self.keyIdentifier {
                .subjectKeyIdentifier(
                    IETF.RFC.`5280`.SubjectKeyIdentifier(
                        keyIdentifier: ISO.`8824`.`1`.OctetString(
                            contentBytes: ArraySlice(try rules.octets(node, identifier: Self.keyIdentifier))
                        )
                    )
                )
            } else {
                .issuerAndSerialNumber(try IETF.RFC.`5652`.IssuerAndSerialNumber(derEncoded: node))
            }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) {
        switch self {
        case .issuerAndSerialNumber(let name): try coder.serialize(name)
        case .subjectKeyIdentifier(let key): try key.serialize(into: &coder, withIdentifier: Self.keyIdentifier)
        }
    }
}
