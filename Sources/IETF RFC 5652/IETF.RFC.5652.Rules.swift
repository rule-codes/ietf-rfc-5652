import ISO_8824_1
import ISO_8825_1

extension IETF.RFC.`5652` {
    enum Rules {
        case basic
        case distinguished
    }
}

extension IETF.RFC.`5652`.Rules {
    func set<Element>(
        _ node: ISO.`8825`.`1`.Node,
        identifier: ISO.`8824`.`1`.Identifier = .set,
        _ read: (ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) -> Element
    ) throws(ISO.`8824`.`1`.Error) -> [Element] {
        if self == .distinguished {
            _ = try ISO.`8825`.`1`.DER.lazySet(of: ISO.`8825`.`1`.`Any`.self, identifier: identifier, rootNode: node)
        }
        guard node.identifier == identifier, case .constructed(let nodes) = node.content else {
            throw ISO.`8824`.`1`.Error.unexpectedFieldType(node.identifier)
        }
        return try nodes.map(read)
    }

    func octets(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier = .octetString) throws(ISO.`8824`.`1`.Error) -> [UInt8] {
        let string =
            switch self {
            case .basic: try ISO.`8824`.`1`.OctetString(berEncoded: node, withIdentifier: identifier)
            case .distinguished: try ISO.`8824`.`1`.OctetString(derEncoded: node, withIdentifier: identifier)
            }
        return Array(string.bytes)
    }
}
