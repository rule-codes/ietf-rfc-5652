import ISO_8824_1
import ISO_8825_1

extension IETF.RFC.`5652` {
    protocol Readable: ISO.`8825`.`1`.BER.ImplicitlyTaggable {
        init(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error)
    }
}

extension IETF.RFC.`5652`.Readable {
    init(_ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        try self.init(IETF.RFC.`5652`.next(&nodes), identifier: Self.defaultIdentifier, by: rules)
    }
}

extension IETF.RFC.`5652`.Readable {
    public init(berEncoded node: ISO.`8825`.`1`.Node, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try self.init(node, identifier: identifier, by: .basic)
    }

    public init(derEncoded node: ISO.`8825`.`1`.Node, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try self.init(node, identifier: identifier, by: .distinguished)
    }
}

extension IETF.RFC.`5652` {
    static func next(_ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) -> ISO.`8825`.`1`.Node {
        guard let node = nodes.next() else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "A required field is missing")
        }
        return node
    }
}
