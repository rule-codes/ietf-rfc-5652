import ISO_8824
import ISO_8825

extension IETF.RFC.`5652` {
    @frozen public enum Version: Int, Hashable, CaseIterable {
        case v0 = 0
        case v1 = 1
        case v2 = 2
        case v3 = 3
        case v4 = 4
        case v5 = 5
    }
}

extension IETF.RFC.`5652`.Version {
    init(_ nodes: inout ISO.`8825`.Node.Collection.Iterator) throws(ISO.`8824`.Error) {
        let number = try Int(derEncoded: &nodes)
        guard let version = Self(rawValue: number) else {
            throw ISO.`8824`.Error.invalidASN1Object(reason: "A CMSVersion is 0 to 5, not \(number)")
        }
        self = version
    }
}
