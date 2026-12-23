import ISO_8824
import ISO_8825

extension IETF.RFC.`5652` {
    enum Rules {
        case basic
        case distinguished
    }
}

extension IETF.RFC.`5652`.Rules {
    func set<Element>(
        _ node: ISO.`8825`.Node,
        identifier: ISO.`8824`.Identifier = .set,
        _ read: (ISO.`8825`.Node) throws(ISO.`8824`.Error) -> Element
    ) throws(ISO.`8824`.Error) -> [Element] {
        if self == .distinguished {
            _ = try ISO.`8825`.DER.lazySet(of: ISO.`8825`.`Any`.self, identifier: identifier, rootNode: node)
        }
        guard node.identifier == identifier, case .constructed(let nodes) = node.content else {
            throw ISO.`8824`.Error.unexpectedFieldType(node.identifier)
        }
        return try nodes.map(read)
    }

    func octets(_ node: ISO.`8825`.Node, identifier: ISO.`8824`.Identifier = .octetString) throws(ISO.`8824`.Error) -> [UInt8] {
        let string =
            switch self {
            case .basic: try ISO.`8824`.OctetString(berEncoded: node, withIdentifier: identifier)
            case .distinguished: try ISO.`8824`.OctetString(derEncoded: node, withIdentifier: identifier)
            }
        return Array(string.bytes)
    }
}
