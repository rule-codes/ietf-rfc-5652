import IETF_RFC_5652
import ISO_8824_1
import ISO_8825_1
import Testing

@Suite
struct `IETF.RFC.5652.ContentInfo Tests` {}

extension `IETF.RFC.5652.ContentInfo Tests` {
    @Test(arguments: [
        Fixture.attached, Fixture.detached, Fixture.plain, Fixture.rsaAttached, Fixture.rsaPlainDetached,
        Fixture.keyIdentified, Fixture.twoSigners, Fixture.data, Fixture.rfc4134Basic, Fixture.rfc4134Fancier,
        Fixture.rfc4134KeyIdentified, Fixture.rfc4134Attributes, Fixture.rfc4134CertificatesOnly,
    ])
    func `a message in DER is written back to the same bytes`(_ bytes: [UInt8]) throws {
        let distinguished = try CMS.ContentInfo(derEncoded: bytes)
        let basic = try CMS.ContentInfo(berEncoded: bytes)

        #expect(try Cryptography.der(distinguished) == bytes)
        #expect(basic == distinguished)
    }

    @Test
    func `indefinite length is read as BER and written as DER`() throws {
        let message = try CMS.ContentInfo(berEncoded: Fixture.indefinite)
        let written = try Cryptography.der(message)

        #expect(throws: ISO.`8824`.`1`.Error.self) { try CMS.ContentInfo(derEncoded: Fixture.indefinite) }
        #expect(message.contentType == .signedData)
        #expect(try CMS.ContentInfo(derEncoded: written) == message)
        #expect(written.starts(with: [0x30, 0x82]))
    }

    @Test
    func `content of an unknown type is kept`() throws {
        let bytes = Fixture.octets("300c06032a0304a0050c03616263")
        let message = try CMS.ContentInfo(derEncoded: bytes)

        #expect(message.contentType == CMS.ContentType([1, 2, 3, 4]))
        #expect(try Cryptography.der(message) == bytes)
        #expect(try CMS.ContentInfo(derEncoded: Fixture.data).contentType == .data)
    }

    @Test(arguments: [
        "3005 06032a0304",
        "3019 06092a864886f70d010702 a00c 300a 020106 3100 3003 06012a",
        "3000",
    ])
    func `a message without content or with an unknown version is refused`(_ hex: String) {
        #expect(throws: ISO.`8824`.`1`.Error.self) { try CMS.ContentInfo(berEncoded: Fixture.octets(hex)) }
    }
}
