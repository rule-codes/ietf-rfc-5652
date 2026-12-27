import IETF_RFC_5280
import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.SignedData Tests` {}

extension `IETF.RFC.5652.SignedData Tests` {
    @Test
    func `certificates and revocation lists of RFC 4134 are read`() throws {
        let only = try Cryptography.signedData(Fixture.rfc4134CertificatesOnly)
        let fancier = try Cryptography.signedData(Fixture.rfc4134Fancier)

        #expect(only.version == .v1)
        #expect(only.signerInfos.isEmpty)
        #expect(only.digestAlgorithms.isEmpty)
        #expect(only.encapContentInfo == CMS.EncapsulatedContentInfo(eContent: nil))
        #expect(only.certificates?.count == 2)
        #expect(only.crls?.count == 1)
        #expect(fancier.certificates?.count == 3)
        #expect(fancier.crls?.count == 1)
        #expect(fancier.signerInfos.count == 1)
        #expect(fancier.signerInfos.first?.unsignedAttrs?.elements.count == 2)
    }

    @Test
    func `content stands in the message or apart from it`() throws {
        #expect(try Cryptography.signedData(Fixture.attached).encapContentInfo.eContent == Fixture.content)
        #expect(try Cryptography.signedData(Fixture.indefinite).encapContentInfo.eContent == Fixture.content)
        #expect(try Cryptography.signedData(Fixture.detached).encapContentInfo.eContent == nil)
    }

    @Test(arguments: [
        Fixture.attached, Fixture.rsaAttached, Fixture.keyIdentified, Fixture.twoSigners, Fixture.rfc4134Basic,
    ])
    func `each signer is checked with its certificate in the message`(_ bytes: [UInt8]) throws {
        let data = try Cryptography.signedData(bytes)

        #expect(!data.signerInfos.isEmpty)
        for signer in data.signerInfos {
            let certificate = try #require(data.certificate(of: signer))
            try data.verify(signer, digesting: Cryptography.digest, verifying: Cryptography.verifier(certificate))
        }
    }

    @Test(arguments: [
        (Fixture.detached, Fixture.attached), (Fixture.rsaPlainDetached, Fixture.rsaAttached),
    ])
    func `detached content is given by the caller`(_ bytes: [UInt8], _ holder: [UInt8]) throws {
        let data = try Cryptography.signedData(bytes)
        let signer = try #require(data.signerInfos.first)
        let certificate = try #require(try Cryptography.signedData(holder).certificate(of: signer))
        let verifier = Cryptography.verifier(certificate)

        #expect(data.certificate(of: signer) == nil)
        try data.verify(signer, detached: Fixture.content, digesting: Cryptography.digest, verifying: verifier)
        #expect(throws: CMS.SignedData.Error.contentMissing) {
            try data.verify(signer, digesting: Cryptography.digest, verifying: verifier)
        }
        #expect(throws: CMS.SignedData.Error.self) {
            try data.verify(signer, detached: Fixture.content + [0], digesting: Cryptography.digest, verifying: verifier)
        }
    }

    @Test(arguments: [Fixture.plain, Fixture.indefinite])
    func `messages without certificates are checked with one given apart`(_ bytes: [UInt8]) throws {
        let data = try Cryptography.signedData(bytes)
        let signer = try #require(data.signerInfos.first)
        let certificate = try #require(try Cryptography.signedData(Fixture.attached).certificate(of: signer))
        let verifier = Cryptography.verifier(certificate)

        try data.verify(signer, digesting: Cryptography.digest, verifying: verifier)
        #expect(throws: CMS.SignedData.Error.contentRepeated) {
            try data.verify(signer, detached: Fixture.content, digesting: Cryptography.digest, verifying: verifier)
        }
    }

    @Test
    func `the version follows from what the message holds`() throws {
        let any = try ISO.`8825`.`1`.`Any`(erasing: CMS.ContentType.data)
        let content = CMS.EncapsulatedContentInfo(eContent: [])
        let other = CMS.EncapsulatedContentInfo(eContentType: CMS.ContentType([1, 2, 3]), eContent: [])
        let keyIdentified = try Cryptography.signedData(Fixture.keyIdentified).signerInfos
        let lists = try #require(try Cryptography.signedData(Fixture.rfc4134CertificatesOnly).crls)

        #expect(CMS.SignedData(encapContentInfo: content, signerInfos: []).version == .v1)
        #expect(CMS.SignedData(encapContentInfo: content, crls: lists, signerInfos: []).version == .v1)
        #expect(CMS.SignedData(encapContentInfo: content, signerInfos: keyIdentified).version == .v3)
        #expect(CMS.SignedData(encapContentInfo: other, signerInfos: []).version == .v3)
        #expect(CMS.SignedData(encapContentInfo: content, certificates: [.v1AttrCert(any)], signerInfos: []).version == .v3)
        #expect(CMS.SignedData(encapContentInfo: content, certificates: [.v2AttrCert(any)], signerInfos: []).version == .v4)
        #expect(CMS.SignedData(encapContentInfo: content, certificates: [.other(any)], signerInfos: []).version == .v5)
        #expect(CMS.SignedData(encapContentInfo: content, crls: [.other(any)], signerInfos: []).version == .v5)
    }

    @Test
    func `sets out of order are read as BER only`() throws {
        let written = try Cryptography.der(try Cryptography.signedData(Fixture.twoSigners))
        let bytes = Fixture.octets(
            "3025 020101 3114 3007 06052b0e03021a 3009 0607 2a8648ce380403 3008 0606 2a864886f70d 3100"
        )

        #expect(try CMS.SignedData(derEncoded: written).signerInfos.count == 2)
        #expect(try CMS.SignedData(berEncoded: bytes).digestAlgorithms.count == 2)
        let swapped = Fixture.octets(
            "3025 020101 3114 3009 0607 2a8648ce380403 3007 06052b0e03021a 3008 0606 2a864886f70d 3100"
        )
        #expect(try CMS.SignedData(berEncoded: swapped).digestAlgorithms.count == 2)
        #expect(throws: ISO.`8824`.`1`.Error.self) { try CMS.SignedData(derEncoded: swapped) }
    }

    @Test
    func `a message that ends early is refused for the missing field`() {
        #expect(throws: ISO.`8824`.`1`.Error.invalidASN1Object(reason: "A required field is missing")) {
            try CMS.SignedData(berEncoded: Fixture.octets("3003 020101"))
        }
    }

    @Test
    func `a sequence in the place of a set is refused as BER and as DER`() {
        let bytes = Fixture.octets("3005 020101 3000")

        #expect(throws: ISO.`8824`.`1`.Error.unexpectedFieldType(.sequence)) { try CMS.SignedData(berEncoded: bytes) }
        #expect(throws: ISO.`8824`.`1`.Error.unexpectedFieldType(.sequence)) { try CMS.SignedData(derEncoded: bytes) }
    }
}
