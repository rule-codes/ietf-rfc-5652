import IETF_RFC_5280
import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.SignerInfo+Signature Tests` {}

extension `IETF.RFC.5652.SignerInfo+Signature Tests` {
    static func certificate(_ bytes: [UInt8]) throws -> IETF.RFC.`5280`.Certificate {
        guard case .certificate(let certificate)? = try Cryptography.signedData(bytes).certificates?.first else {
            throw ISO.`8824`.`1`.Error.invalidASN1Object(reason: "No certificate")
        }
        return certificate
    }

    static func identifier(_ certificate: IETF.RFC.`5280`.Certificate) -> CMS.SignerIdentifier {
        .issuerAndSerialNumber(
            CMS.IssuerAndSerialNumber(
                issuer: certificate.tbsCertificate.issuer,
                serialNumber: certificate.tbsCertificate.serialNumber
            )
        )
    }

    static func sign(
        type: CMS.ContentType = .data,
        _ attributes: CMS.Attributes?,
        digesting digest: (IETF.RFC.`5280`.AlgorithmIdentifier, [UInt8]) -> [UInt8]? = Cryptography.digest,
        signing sign: ([UInt8]) -> [UInt8]? = Cryptography.p256
    ) throws -> CMS.SignerInfo {
        try CMS.SignerInfo(
            signing: Fixture.content,
            type: type,
            sid: identifier(certificate(Fixture.attached)),
            digestAlgorithm: Cryptography.sha256,
            signedAttrs: attributes,
            signatureAlgorithm: Cryptography.ecdsa,
            digesting: digest,
            signing: sign
        )
    }

    @Test
    func `the signed bytes are the attributes as a set in DER`() throws {
        let signer = try #require(try Cryptography.signedData(Fixture.attached).signerInfos.first)
        let plain = try #require(try Cryptography.signedData(Fixture.plain).signerInfos.first)
        let bytes = try signer.bytes(signing: Fixture.content)

        #expect(bytes.first == 0x31)
        #expect(try CMS.Attributes(derEncoded: bytes) == signer.signedAttrs)
        #expect(try plain.bytes(signing: Fixture.content) == Fixture.content)
    }

    @Test
    func `the digest and attributes of RFC 4134 section 4_10 agree`() throws {
        let data = try Cryptography.signedData(Fixture.rfc4134Attributes)
        let signer = try #require(data.signerInfos.first)

        #expect(data.encapContentInfo.eContent == Fixture.exampleContent)
        try data.verify(signer, digesting: Cryptography.digest) { _, bytes in bytes.first == 0x31 }
        #expect(throws: CMS.SignerInfo.Error.messageDigest) {
            try signer.verify(Fixture.content, digesting: Cryptography.digest) { _, _ in true }
        }
    }

    @Test
    func `a changed byte in content, attribute or signature is refused`() throws {
        let data = try Cryptography.signedData(Fixture.attached)
        let signer = try #require(data.signerInfos.first)
        let verifier = Cryptography.verifier(try Self.certificate(Fixture.attached))
        var content = Fixture.content
        content[0] ^= 1
        var attributes = try #require(signer.signedAttrs)
        let time = try #require(attributes.elements.firstIndex { $0.type == CMS.SigningTime.attributeType })
        attributes.elements[time].values = [
            try ISO.`8825`.`1`.`Any`(
                erasing: IETF.RFC.`5280`.Time(
                    ISO.`8824`.`1`.GeneralizedTime(
                        year: 2020,
                        month: 1,
                        day: 1,
                        hours: 0,
                        minutes: 0,
                        seconds: 0,
                        fractionalSeconds: 0
                    )
                )
            )
        ]
        var signature = signer.signature
        signature[signature.endIndex - 1] ^= 1

        #expect(throws: CMS.SignerInfo.Error.messageDigest) {
            try signer.verify(content, digesting: Cryptography.digest, verifying: verifier)
        }
        #expect(throws: CMS.SignerInfo.Error.signature) {
            try signer.changed(attributes, signer.signature)
                .verify(Fixture.content, digesting: Cryptography.digest, verifying: verifier)
        }
        #expect(throws: CMS.SignerInfo.Error.signature) {
            try signer.changed(signer.signedAttrs, signature)
                .verify(Fixture.content, digesting: Cryptography.digest, verifying: verifier)
        }
    }

    @Test
    func `a digest attribute that is missing or given twice is refused`() throws {
        let signer = try #require(try Cryptography.signedData(Fixture.attached).signerInfos.first)
        let attributes = try #require(signer.signedAttrs)
        let type = CMS.MessageDigest.attributeType
        let without = attributes.elements.filter { $0.type != type }
        let twice = attributes.elements + attributes.elements.filter { $0.type == type }

        #expect(throws: CMS.SignerInfo.Error.attribute(.missing(type))) {
            try signer.changed(CMS.Attributes(without), signer.signature)
                .verify(Fixture.content, digesting: Cryptography.digest) { _, _ in true }
        }
        #expect(throws: CMS.SignerInfo.Error.attribute(.repeated(type))) {
            try signer.changed(CMS.Attributes(twice), signer.signature)
                .verify(Fixture.content, digesting: Cryptography.digest) { _, _ in true }
        }
    }

    @Test
    func `another content type or an unknown digest is refused`() throws {
        let signer = try #require(try Cryptography.signedData(Fixture.attached).signerInfos.first)

        #expect(throws: CMS.SignerInfo.Error.contentType(.data)) {
            try signer.verify(Fixture.content, type: .signedData, digesting: Cryptography.digest) { _, _ in true }
        }
        #expect(throws: CMS.SignerInfo.Error.digestAlgorithm(signer.digestAlgorithm)) {
            try signer.verify(Fixture.content, digesting: { _, _ in nil }, verifying: { _, _ in true })
        }
    }

    @Test(arguments: [nil, CMS.Attributes()])
    func `a message made here is read back and checked`(_ attributes: CMS.Attributes?) throws {
        let certificate = try Self.certificate(Fixture.attached)
        let signer = try Self.sign(attributes)
        let message = CMS.ContentInfo.signedData(
            CMS.SignedData(
                encapContentInfo: CMS.EncapsulatedContentInfo(eContent: Fixture.content),
                certificates: [.certificate(certificate)],
                signerInfos: [signer]
            )
        )
        let data = try Cryptography.signedData(Cryptography.der(message))

        #expect(try CMS.ContentInfo(derEncoded: Cryptography.der(message)) == .signedData(data))
        #expect(data.digestAlgorithms == [Cryptography.sha256])
        #expect(data.signerInfos.first?.signedAttrs?.elements.count == attributes.map { _ in 2 })
        try data.verify(
            try #require(data.signerInfos.first),
            digesting: Cryptography.digest,
            verifying: Cryptography.verifier(certificate)
        )
    }

    @Test
    func `a signer with an RSA key is made with a signing time and detached content`() throws {
        let certificate = try Self.certificate(Fixture.rsaAttached)
        let time = try IETF.RFC.`5280`.Time(
            ISO.`8824`.`1`.GeneralizedTime(
                year: 2026,
                month: 12,
                day: 23,
                hours: 21,
                minutes: 0,
                seconds: 0,
                fractionalSeconds: 0
            )
        )
        var attributes = CMS.Attributes()
        try attributes.append(CMS.SigningTime(time))
        let signer = try CMS.SignerInfo(
            signing: Fixture.content,
            sid: Self.identifier(certificate),
            digestAlgorithm: Cryptography.sha256,
            signedAttrs: attributes,
            signatureAlgorithm: Cryptography.rsa,
            digesting: Cryptography.digest,
            signing: Cryptography.rsa
        )
        let written = CMS.SignedData(encapContentInfo: CMS.EncapsulatedContentInfo(eContent: nil), signerInfos: [signer])
        let data = try CMS.SignedData(derEncoded: Cryptography.der(written))
        let read = try #require(data.signerInfos.first)

        #expect(try read.signedAttrs?.value(of: CMS.SigningTime.self).time == time)
        try data.verify(
            read,
            detached: Fixture.content,
            digesting: Cryptography.digest,
            verifying: Cryptography.verifier(certificate)
        )
    }

    @Test
    func `a signer named by its key identifier has version 3`() throws {
        let sid = try #require(try Cryptography.signedData(Fixture.keyIdentified).signerInfos.first).sid
        let certificate = try Self.certificate(Fixture.keyIdentified)
        let signer = try CMS.SignerInfo(
            signing: Fixture.content,
            sid: sid,
            digestAlgorithm: Cryptography.sha256,
            signatureAlgorithm: Cryptography.ecdsa,
            digesting: Cryptography.digest,
            signing: Cryptography.p256
        )
        let read = try CMS.SignerInfo(derEncoded: Cryptography.der(signer))

        #expect(signer.version == .v3)
        #expect(read == signer)
        try read.verify(Fixture.content, digesting: Cryptography.digest, verifying: Cryptography.verifier(certificate))
    }

    @Test
    func `a signer that cannot be made is refused with the reason`() throws {
        var attributes = CMS.Attributes()
        try attributes.append(CMS.MessageDigest([1]))
        let other = CMS.ContentType([1, 2, 3])

        #expect(throws: CMS.SignerInfo.Error.attributesMissing) { try Self.sign(type: other, nil) }
        #expect(throws: CMS.SignerInfo.Error.attribute(.repeated(CMS.MessageDigest.attributeType))) {
            try Self.sign(attributes)
        }
        #expect(throws: CMS.SignerInfo.Error.digestAlgorithm(Cryptography.sha256)) {
            try Self.sign(CMS.Attributes(), digesting: { _, _ in nil })
        }
        #expect(throws: CMS.SignerInfo.Error.signature) { try Self.sign(CMS.Attributes(), signing: { _ in nil }) }
        #expect(try Self.sign(type: other, CMS.Attributes()).signedAttrs?.value(of: CMS.ContentType.self) == other)
    }
}

extension CMS.SignerInfo {
    fileprivate func changed(_ attributes: CMS.Attributes?, _ signature: [UInt8]) throws -> Self {
        var coder = ISO.`8825`.`1`.DER.Serializer()
        try coder.appendConstructedNode(identifier: .sequence) {
            (coder: inout ISO.`8825`.`1`.DER.Serializer) throws(ISO.`8824`.`1`.Error) in
            try coder.serialize(version.rawValue)
            try coder.serialize(sid)
            try coder.serialize(digestAlgorithm)
            try coder.serializeOptionalImplicitlyTagged(
                attributes,
                withIdentifier: ISO.`8824`.`1`.Identifier(tagWithNumber: 0, tagClass: .contextSpecific)
            )
            try coder.serialize(signatureAlgorithm)
            try coder.serialize(ISO.`8824`.`1`.OctetString(contentBytes: ArraySlice(signature)))
        }
        return try Self(derEncoded: coder.serializedBytes)
    }
}
