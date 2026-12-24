import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.CertificateChoices Tests` {}

extension `IETF.RFC.5652.CertificateChoices Tests` {
    @Test
    func `each other form of certificate is kept by its tag`() throws {
        let forms = try ["a003020101", "a103020101", "a203020101", "a303020101"].map(Fixture.octets).map {
            (bytes: [UInt8]) in (bytes, try CMS.CertificateChoices(derEncoded: bytes), try ISO.`8825`.`1`.`Any`(derEncoded: bytes))
        }

        #expect(
            forms.map(\.1) == [
                .extendedCertificate(forms[0].2), .v1AttrCert(forms[1].2), .v2AttrCert(forms[2].2), .other(forms[3].2),
            ]
        )
        for (bytes, choice, _) in forms {
            #expect(try Cryptography.der(choice) == bytes)
        }
        #expect(throws: ISO.`8824`.`1`.Error.self) {
            try CMS.CertificateChoices(derEncoded: Fixture.octets("a403020101"))
        }
    }
}
