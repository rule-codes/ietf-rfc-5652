import IETF_RFC_5280
import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.SignerIdentifier Tests` {
    @Test
    func `an issuer in another case and spacing identifies the certificate`() throws {
        let certificate = try `IETF.RFC.5652.SignerInfo+Signature Tests`.certificate(Fixture.attached)
        let serialNumber = certificate.tbsCertificate.serialNumber
        func identifier(_ commonName: String) throws -> CMS.SignerIdentifier {
            let attribute = IETF.RFC.`5280`.AttributeTypeAndValue(
                type: [2, 5, 4, 3],
                value: try ISO.`8825`.`1`.`Any`(erasing: ISO.`8824`.`1`.UTF8String(commonName))
            )
            return .issuerAndSerialNumber(
                CMS.IssuerAndSerialNumber(issuer: IETF.RFC.`5280`.Name([.init([attribute])]), serialNumber: serialNumber)
            )
        }

        #expect(try identifier("p-256  SIGNER").identifies(certificate))
        #expect(!(try identifier("p-256 Other").identifies(certificate)))
    }

    @Test
    func `a key identifier identifies only the certificate that states it`() throws {
        let signer = try #require(try Cryptography.signedData(Fixture.keyIdentified).signerInfos.first)

        #expect(signer.sid.identifies(try `IETF.RFC.5652.SignerInfo+Signature Tests`.certificate(Fixture.keyIdentified)))
        #expect(!signer.sid.identifies(try `IETF.RFC.5652.SignerInfo+Signature Tests`.certificate(Fixture.rsaAttached)))
    }
}
