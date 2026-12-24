public import IETF_RFC_5280
public import ISO_8824_1

extension IETF.RFC.`5652`.SignerInfo {
    @frozen public enum Error: Swift.Error, Hashable {
        case attributesMissing
        case attribute(IETF.RFC.`5652`.Attributes.Error)
        case contentType(IETF.RFC.`5652`.ContentType)
        case digestAlgorithm(IETF.RFC.`5280`.AlgorithmIdentifier)
        case messageDigest
        case signature
        case encoding(ISO.`8824`.`1`.Error)
    }
}
