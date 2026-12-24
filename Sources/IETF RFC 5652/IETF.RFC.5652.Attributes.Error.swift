public import ISO_8824_1

extension IETF.RFC.`5652`.Attributes {
    @frozen public enum Error: Swift.Error, Hashable {
        case missing(ISO.`8824`.`1`.ObjectIdentifier)
        case repeated(ISO.`8824`.`1`.ObjectIdentifier)
        case malformed(ISO.`8824`.`1`.ObjectIdentifier)
    }
}
