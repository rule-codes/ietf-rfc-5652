public import IETF_RFC_5280
public import ISO_8824_1
public import ISO_8825_1

extension IETF.RFC.`5652` {
    @frozen public struct SignedData: Hashable {
        public let version: IETF.RFC.`5652`.Version

        public let digestAlgorithms: [IETF.RFC.`5280`.AlgorithmIdentifier]

        public let encapContentInfo: IETF.RFC.`5652`.EncapsulatedContentInfo

        public let certificates: [IETF.RFC.`5652`.CertificateChoices]?

        public let crls: [IETF.RFC.`5652`.RevocationInfoChoice]?

        public let signerInfos: [IETF.RFC.`5652`.SignerInfo]
    }
}

extension IETF.RFC.`5652`.SignedData {
    public init(
        encapContentInfo: IETF.RFC.`5652`.EncapsulatedContentInfo,
        certificates: [IETF.RFC.`5652`.CertificateChoices]? = nil,
        crls: [IETF.RFC.`5652`.RevocationInfoChoice]? = nil,
        signerInfos: [IETF.RFC.`5652`.SignerInfo]
    ) {
        var digestAlgorithms: [IETF.RFC.`5280`.AlgorithmIdentifier] = []
        digestAlgorithms.reserveCapacity(signerInfos.count)
        for signer in signerInfos where !digestAlgorithms.contains(signer.digestAlgorithm) {
            digestAlgorithms.append(signer.digestAlgorithm)
        }
        self.init(
            version: Self.version(encapContentInfo, certificates ?? [], crls ?? [], signerInfos),
            digestAlgorithms: digestAlgorithms,
            encapContentInfo: encapContentInfo,
            certificates: certificates,
            crls: crls,
            signerInfos: signerInfos
        )
    }

    static func version(
        _ content: IETF.RFC.`5652`.EncapsulatedContentInfo,
        _ certificates: [IETF.RFC.`5652`.CertificateChoices],
        _ crls: [IETF.RFC.`5652`.RevocationInfoChoice],
        _ signers: [IETF.RFC.`5652`.SignerInfo]
    ) -> IETF.RFC.`5652`.Version {
        let hasOther =
            certificates.contains { if case .other = $0 { true } else { false } }
            || crls.contains { if case .other = $0 { true } else { false } }
        if hasOther { return .v5 }
        if certificates.contains(where: { if case .v2AttrCert = $0 { true } else { false } }) { return .v4 }
        let hasAttribute = certificates.contains { if case .v1AttrCert = $0 { true } else { false } }
        let isLater = hasAttribute || content.eContentType != .data || signers.contains { $0.version == .v3 }
        return isLater ? .v3 : .v1
    }

    public func certificate(of signer: IETF.RFC.`5652`.SignerInfo) -> IETF.RFC.`5280`.Certificate? {
        for case .certificate(let certificate) in self.certificates ?? [] where signer.sid.identifies(certificate) {
            return certificate
        }
        return nil
    }

    public func verify(
        _ signer: IETF.RFC.`5652`.SignerInfo,
        detached content: [UInt8]? = nil,
        digesting digest: (IETF.RFC.`5280`.AlgorithmIdentifier, [UInt8]) -> [UInt8]?,
        verifying signature: (IETF.RFC.`5652`.SignerInfo, [UInt8]) -> Bool
    ) throws(Error) {
        guard self.encapContentInfo.eContent == nil || content == nil else { throw .contentRepeated }
        guard let content = self.encapContentInfo.eContent ?? content else { throw .contentMissing }
        do throws(IETF.RFC.`5652`.SignerInfo.Error) {
            try signer.verify(
                content,
                type: self.encapContentInfo.eContentType,
                digesting: digest,
                verifying: signature
            )
        } catch {
            throw .signer(error)
        }
    }
}

extension IETF.RFC.`5652`.SignedData: IETF.RFC.`5652`.Readable {
    static let certificateSet = ISO.`8824`.`1`.Identifier(tagWithNumber: 0, tagClass: .contextSpecific)

    static let revocationSet = ISO.`8824`.`1`.Identifier(tagWithNumber: 1, tagClass: .contextSpecific)

    public static var defaultIdentifier: ISO.`8824`.`1`.Identifier { .sequence }

    init(_ node: ISO.`8825`.`1`.Node, identifier: ISO.`8824`.`1`.Identifier, by rules: IETF.RFC.`5652`.Rules) throws(ISO.`8824`.`1`.Error) {
        self = try ISO.`8825`.`1`.DER.sequence(node, identifier: identifier) { (nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator) throws(ISO.`8824`.`1`.Error) in
            Self(
                version: try IETF.RFC.`5652`.Version(&nodes),
                digestAlgorithms: try rules.set(IETF.RFC.`5652`.next(&nodes)) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in
                    try IETF.RFC.`5280`.AlgorithmIdentifier(derEncoded: node)
                },
                encapContentInfo: try IETF.RFC.`5652`.EncapsulatedContentInfo(&nodes, by: rules),
                certificates: try Self.choices(&nodes, tagged: Self.certificateSet, by: rules),
                crls: try Self.choices(&nodes, tagged: Self.revocationSet, by: rules),
                signerInfos: try rules.set(IETF.RFC.`5652`.next(&nodes)) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in
                    try IETF.RFC.`5652`.SignerInfo(node, identifier: .sequence, by: rules)
                }
            )
        }
    }

    static func choices<Choice: ISO.`8825`.`1`.DER.Parseable>(
        _ nodes: inout ISO.`8825`.`1`.Node.Collection.Iterator,
        tagged identifier: ISO.`8824`.`1`.Identifier,
        by rules: IETF.RFC.`5652`.Rules
    ) throws(ISO.`8824`.`1`.Error) -> [Choice]? where Choice.ASN1Failure == ISO.`8824`.`1`.Error {
        try ISO.`8825`.`1`.DER.optionalImplicitlyTagged(
            &nodes,
            tagNumber: identifier.tagNumber,
            tagClass: identifier.tagClass
        ) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in
            try rules.set(node, identifier: identifier) { (node: ISO.`8825`.`1`.Node) throws(ISO.`8824`.`1`.Error) in try Choice(derEncoded: node) }
        }
    }

    public func serialize(into coder: inout ISO.`8825`.`1`.DER.Serializer, withIdentifier identifier: ISO.`8824`.`1`.Identifier) throws(ISO.`8824`.`1`.Error) {
        try coder.appendConstructedNode(identifier: identifier) { (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(self.version.rawValue)
            try coder.serializeSetOf(self.digestAlgorithms)
            try coder.serialize(self.encapContentInfo)
            if let certificates = self.certificates {
                try coder.serializeSetOf(certificates, identifier: Self.certificateSet)
            }
            if let crls = self.crls {
                try coder.serializeSetOf(crls, identifier: Self.revocationSet)
            }
            try coder.serializeSetOf(self.signerInfos)
        }
    }
}
